# OpenLET 仿真部署排坑指南：数据集与仿真「手臂 / 末端手部偏移」排查与修复（5W / 4Pro 通用）

> **用途**：排查并修复 OpenLET 部署仿真时，训练数据集里的 `observation.state / action` 与 `LeTools-Learning` 仿真环境之间出现的手臂初始偏移、闲置臂甩零、末端灵巧手/夹爪量纲缩放不一致问题。
> **说明**：与 [头部相机角度对齐排坑指南](head-camera-alignment.md) 配套使用，专门覆盖手臂与末端手部偏移问题。以下方案均已在 **5W 任务一（线上 81.99 分）** 与 **4Pro 食品盒收纳** 实战验证。

---

## 一、先做 1 分钟诊断：一眼定位你中了哪一类坑

不要猜，把 **训练数据集 `frame_index == 0` 的 `observation.state`** 和 **仿真 `env.reset()` 刚结束时 `get_obs()["observation.state"]`** 逐维相减打印出来，同时统计数据集与仿真里末端手指/夹爪的 `[min, max]` 范围：

| 现象 | 对应的根因 | 跳到对应修法 |
|---|---|---|
| 手指/夹爪最大幅值成倍偏差（5W 差 **1.57 倍**，4Pro 差 **0.8 / 255 倍**），仿真里手捏不紧 | **坑 1：末端量纲缩放不一致** | 看第二节 · 坑 1 |
| 单臂任务一发动作，另一只不用的手臂突然猛甩回垂下/撞桌 | **坑 2：闲置手臂 `arm_init` 没锁定，被拉回全 0** | 看第二节 · 坑 2 |
| 第 0 步工作手臂 7 关节与数据集第 0 帧差了零点几弧度，或手腕画面里手指初始姿态明显不对 | **坑 3：起始预备位姿 / 手部复位未与专家脚本对齐** | 看第二节 · 坑 3 |

---

## 二、三大实锤坑与已验证修法

### 坑 1：末端手 / 夹爪量纲缩放偏移（最隐蔽、最致命）

#### A. 5W 机型（`eef_type: sg100` 11 维灵巧手）—— 1.57 倍偏移
- **根因**：官方 5W LeRobot 数据集里的 SG100 11 维手指关节统一**除以了 `1.57`**（归一化后多数指关节上限在 `~1.0`，拇指下限约 `-1.59`）；但 `LeTools-Learning` 的 `obs_buffer.py`（`sg100State_callback`）和 `KuavoBaseRosEnv.py`（`_control_eef`）都是**按原始弧度直接透传**，完全没有做 `1.57` 换算！
- **后果**：观测喂进模型大了 1.57 倍，模型输出下发给仿真又小了 1.57 倍，手根本握不紧，零件一抬就滑脱。
- **修法**：在模型前后处理器外包一层双向精确换算（只动部署边界，不改权重、不改 `LeTools-Learning` 源码）：

```python
import numpy as np
import torch

STATE = "observation.state"
HAND = slice(7, 18)                 # 单臂 7 臂 + 11 指；双臂请按实际手指切片调整
SG100_SCALE = float(np.float32(1.57))

def adapt_sg100_processors(preprocessor, postprocessor):
    def observation_to_policy(observation):
        state = observation[STATE].clone()
        state[:, HAND] /= SG100_SCALE   # 仿真原始弧度 -> 数据集量纲
        return preprocessor({**observation, STATE: state})

    def policy_to_action(action):
        physical = postprocessor(action).clone()
        physical[:, HAND] *= SG100_SCALE  # 数据集量纲 -> 仿真原始弧度
        return physical

    return observation_to_policy, policy_to_action
```

#### B. 4Pro 机型（`eef_type: rq2f85` 二指夹爪）—— `0.8` / `255` 核对
- **根因**：`LeTools-Learning` 部署端读 `/gripper/state` 时会 **`/ 0.8`**（`obs_buffer.py`），下发 `/gripper/command` 时会 **`* 255`**（`KuavoBaseRosEnv.py`）。
- **修法**：核对你的训练数据集 `parquet` 里夹爪列的 `[min, max]` 是否为 `[0, 1]` 归一化值：
  - 若数据集已是 `[0, 1]`，直接对齐默认链路即可（但要检查闲置那侧夹爪观测是否有 `0.001` 级抖动，必要时在部署边界把闲置侧动作锁 `0.0`）；
  - 若数据集存的是原始 `[0, 0.8]` 或 `[0, 255]`，必须像上面那样在前后处理器里做对称换算，不能一边缩放一边不缩放。

---

### 坑 2：单臂任务闲置手臂甩回全 0（`prepare_inactive_hold` 失效）

- **根因**：`KuavoBaseRosEnv` 里 `self.arm_init` 默认初始化为全 `0`（`np.zeros(14)`），而原版 `prepare_inactive_hold()` 只支持 `qiangnao` 和 `leju_claw`，遇到 `sg100` 不会生效。单臂控制时另一只闲置手臂如果不锁定，一发指令就会甩回全 `0` 位姿，轻则挡镜头、重则撞翻桌面。
- **修法**：在自定义的 `KuavoSimEnv` 子类里重写 `prepare_inactive_hold()`，启动时直接从 `/sensors_data_raw` 读取真实双臂关节角，锁住闲置那一侧：

```python
import numpy as np
import rospy
from kuavo_deploy.config import get_arm_joint_slice
from kuavo_deploy.kuavo_env.KuavoSimEnv import KuavoSimEnv
from kuavo_humanoid_sdk.msg.kuavo_msgs.msg import sensorsData

PLATFORM_TYPE = "5w"          # 4Pro 改为 "4pro"
INACTIVE_SLICE = slice(0, 7)  # 只用右臂时锁左臂 [:7]；只用左臂时改 slice(7, 14)

class SafeArmSimEnv(KuavoSimEnv):
    def prepare_inactive_hold(self):
        if getattr(self, "_inactive_arm_held", False):
            return
        msg = rospy.wait_for_message("/sensors_data_raw", sensorsData, timeout=8)
        begin, end = get_arm_joint_slice(PLATFORM_TYPE)
        arms = np.asarray(msg.joint_data.joint_q[begin:end], dtype=np.float64)
        if arms.shape != (14,) or not np.isfinite(arms).all():
            raise ValueError("Expected 14 finite measured arm positions at reset")
        self.arm_init[INACTIVE_SLICE] = arms[INACTIVE_SLICE]
        self._inactive_arm_held = True
```

---

### 坑 3：起始手/臂位姿与专家脚本 `frame_index == 0` 不对齐

- **根因**：
  1. 某些赛题的专家脚本在开始录制第 0 帧之前，会先把手腕移动到预备姿态（例如 5W 任务一右臂第 0 帧起点是 `[-0.169, -0.716, +0.347, -1.861, +0.653, +0.169, +0.680]`，不是全 0）。如果仿真评测入口 `model_entry.py` 启动后的初始臂姿和数据集 `frame_index == 0` 不一致，策略第 0 步就会遭遇分布外状态（OOD）。
  2. 另外，`KuavoSimEnv._reset_eef()` 原版是空实现（`return`），而 `config.py` 里默认的 `sg100_init_pose`（`[1.57, -2.46, ..., 3.1, ...]`）又和数据集第 0 帧的全 `~0.0` 不一致，**千万不要贸然调用父类 `_reset_eef()` 去覆写仿真默认手姿**。
- **修法与验收标准**：
  1. 对照对应赛题专家脚本（`kuavo-ros-opensource/src/data_challenge_simulator/examples/`）和评测入口，确认仿真 `reset()` 后的第 0 步是否已落到专家录包的起点；
  2. 若评测入口确实漏了起始预备动作，可在 `reset()` 末尾加一段平滑过渡到专家起点的初始化并等稳帧（同头部低头等待逻辑），再取第 0 帧观测；
  3. **验收基准**（参考我们 5W 任务一实测通过线）：仿真第 0 步 `observation.state` 减去数据集 500 条 `frame_index == 0` 均值后：
     - 工作手臂 7 关节误差落在训练集正常随机化范围内（我们实测 `≤ 0.032 rad`）；
     - 末端手指/夹爪误差极小（我们实测 `≤ 0.0031 rad`）。

> 团队合作仓 `dev/pqeos` 分支中已有完整可跑的参考实现：`policies/task1/v2/task1_dual_act_boundary.py`。

---

## 三、附：可直接发给 Codex 的一键排查与修复提示词

```markdown
怀疑我当前赛题在「训练数据集」与「仿真部署环境」之间存在手臂/末端手部偏移，请按以下四步实测排查并给出修复方案（先只读排查，定位后再改我的部署边界，不改原始仓库源码）：

1. **数据集第 0 帧与全局量程统计**：读取我当前赛题 LeRobot 数据集的 parquet，计算所有 episode 在 `frame_index == 0` 时 `observation.state` 的逐维均值和标准差，以及全量帧 `observation.state` / `action` 每一维的 `[min, max]`。
2. **仿真第 0 步实测对照**：打印仿真 `env.reset()` 刚结束时 `get_obs()["observation.state"]`（以及 `/sensors_data_raw` 双臂 14 维），与第 1 步的数据集 `frame_index == 0` 均值逐维相减，明确判断：
   - 工作手臂前 7 维（或双臂 14 维）是否存在系统性初始位姿偏移？
   - 末端手/夹爪是否存在量纲缩放不一致（如 5W SG100 缺 `1.57` 双向换算，或 4Pro RQ2F85 存在 `0.8 / 255` 换算不匹配）？
   - 单臂任务时闲置手臂是否被 `arm_init` 默认全 0 拉偏？
   - 手部初始姿态是否被默认 `sg100_init_pose` 或错误 `_reset_eef()` 改歪？
3. **对应修复**：
   - 若为量纲偏移：在部署前后处理器外包一层精确双向缩放（如 SG100 观测 `/ 1.57`、动作 `* 1.57`）；
   - 若为闲置臂甩零：在自定义 `KuavoSimEnv` 子类重写 `prepare_inactive_hold()` 从 `/sensors_data_raw` 锁定闲置臂；
   - 若为初始位姿未对齐：对照对应赛题官方专家脚本补齐 `reset()` 初始位姿对齐与稳帧等待。
4. **验收**：修复后再次打印第 0 步 `sim_state - dataset_f0_mean` 对照表，并抽查一个抓取闭合帧确认末端动作量纲 1:1 匹配。
```
