# OpenLET 仿真部署排坑指南：头部相机角度与专家脚本对齐（5W / 4Pro 通用）

> **用途**：解决仿真部署时头部摄像头视角与训练数据（官方专家采集脚本）不一致，导致策略一开局就看歪、抓空或卡死的问题。已在 **5W 任务一（81.99 分）** 与 **4Pro 食品盒收纳** 实测验证。

---

## 一、为什么会差？里面藏着两层坑

1. **第一层坑：`deploy.yaml` 默认角度与赛题专家脚本不一致**
   - `LeTools-Learning` 默认模板里的 `head_init` 是通用值，而每道赛题官方专家采集数据时，低头角度各不相同：
     - 5W 任务一（零件取放拨杆）：低头 **20°**（`0.349066 rad`）
     - 4Pro 食品盒收纳：低头 **25°**（`0.436332 rad`）
   - 另一个高频失误是**混用角度制（deg）与弧度制（rad）**，或者漏看 `yaw`（左右偏航角）和正负号。

2. **第二层坑：只改 `deploy.yaml` 仍然会歪（最隐蔽）**
   - `KuavoSimEnv.reset()` 发完头部目标角度后，头部关节转到位 + 摄像头刷新最新一帧需要物理时间。
   - 如果发完命令立刻执行第 0 步推理，模型吃进去的是「头部正在往下转、还没到位」的半路旧图，开局轨迹直接跑偏。
   - 实测对比：把头部到位后的稳帧等待从 `0.5s` 砍到 `0.1s` 后，线上 100 轮里开局 0 分卡死的轮次直接从 2 轮涨到了 11 轮。

---

## 二、四步标准修复流程

### 第 1 步：去官方专家脚本里查真实角度（不要猜）

在 `kuavo-ros-opensource/src/data_challenge_simulator/examples/` 中打开你对应赛题的专家采集脚本，搜索关键词：
`control_robot_head`、`head`、`pitch`、`yaw`、`head_init`。

确认三件事：
1. 脚本里写的是**角度（deg）**还是**弧度（rad）**；
2. 正负号方向（低头通常是正 `pitch`）；
3. `yaw`（第一维）是不是 `0.0`。

常用角度 → 弧度速查（公式：`rad = deg × π / 180`）：

| 角度（deg） | 弧度（rad） |
|---:|---:|
| 10° | `0.174533` |
| 15° | `0.261799` |
| 20° | `0.349066` |
| 25° | `0.436332` |
| 30° | `0.523599` |

---

### 第 2 步：在 `configs/deploy/deploy.yaml` 中写死真实弧度

`deploy.yaml` 的 `head_init` 吃的是 **`[yaw_rad, pitch_rad]`（弧度制）**：

```yaml
env:
  image_size: [640, 480]
  camera_encoding: jpeg
  head_init: [0.0, 0.349066]   # 示例为低头 20°，请替换为第 1 步查到的真实弧度
```

> **顺手检查同源坑（分辨率缩放）**：如果你的模型是用原生 `480×640` 训练的，检查部署环境里的 `obs_key_map`，确保没有被 `resize_wh` 偷偷二次缩放或裁切。

---

### 第 3 步：在 `reset()` 末尾加「等头部真实到位 + 稳帧 0.5 秒」

不要依赖 `super().reset()` 自己等完。在自定义环境子类（继承 `KuavoSimEnv`）中重写 `reset()`，监听 `/sensors_data_raw` 的末端两维头部关节 `joint_q[-2]`（yaw）和 `joint_q[-1]`（pitch），确认真实到位后再稳帧 `0.5s` 重取观测：

```python
import time
import numpy as np
import rospy
from kuavo_deploy.kuavo_env.KuavoSimEnv import KuavoSimEnv
from kuavo_humanoid_sdk.msg.kuavo_msgs.msg import sensorsData

TARGET_HEAD_YAW_RAD = 0.0        # 替换为专家脚本真实 yaw（弧度）
TARGET_HEAD_PITCH_RAD = 0.349066 # 替换为专家脚本真实 pitch（弧度）
HEAD_TOL_RAD = 0.015             # 约 0.86° 容差


class AlignedHeadSimEnv(KuavoSimEnv):
    def reset(self, **kwargs):
        observation, info = super().reset(**kwargs)
        deadline = time.monotonic() + 4.0
        while time.monotonic() < deadline:
            try:
                msg = rospy.wait_for_message(
                    "/sensors_data_raw",
                    sensorsData,
                    timeout=max(0.05, deadline - time.monotonic()),
                )
            except rospy.ROSException:
                break
            q = list(msg.joint_data.joint_q)
            if (
                len(q) >= 2
                and np.isfinite(q[-2])
                and np.isfinite(q[-1])
                and abs(q[-2] - TARGET_HEAD_YAW_RAD) <= HEAD_TOL_RAD
                and abs(q[-1] - TARGET_HEAD_PITCH_RAD) <= HEAD_TOL_RAD
            ):
                break
        # 关键：不要砍短 0.5s，确保摄像头最新图像帧已刷新落位
        time.sleep(0.5)
        return self.get_obs(), info
```

> 团队合作仓 `dev/pqeos` 分支中已有完整可运行的参考实现：`policies/task1/v2/task1_dual_act_boundary.py` 中的 `Task1DualCamSimulator`。

---

### 第 4 步：两项必过验收门禁（2 分钟立判是否真对齐）

修完后不要盲传天池，先在本地过这两条检查：

1. **数值门禁**：在第 0 步模型推理前打印一次 `/sensors_data_raw` 的 `joint_q[-2:]`，确认实测 `yaw / pitch` 与专家脚本目标值误差 **`< 0.017 rad`（< 1°）**。
2. **画面门禁（最可靠）**：
   - 从官方训练数据集里抽 1 张 `frame_index == 0` 的 `observation.images.head_cam_h` 图像；
   - 把仿真刚 `reset()` 完拿到的第 0 帧 `head_cam_h` 和它左右拼图对比；
   - 肉眼核对**桌面边沿、料盒、关键物体在画面里的上下左右位置和画面比例完全一致**，才算真正修好。

---

## 三、附：可直接发给 Codex 的修复提示词

```markdown
我的部署仿真里头部摄像头视角和训练专家脚本存在偏差，请帮我按以下四步排查并修复：

1. 在官方仿真源码 `kuavo-ros-opensource/src/data_challenge_simulator/examples/` 中找到我当前赛题对应的专家采集脚本，查出准确的头部目标角（区分角度 deg / 弧度 rad、yaw 与 pitch、正负号），换算成弧度。
2. 将 `configs/deploy/deploy.yaml` 中的 `head_init` 改为对应的 `[yaw_rad, pitch_rad]`，并核对 `obs_key_map` 中相机分辨率与训练时保持一致（无多余 `resize_wh` 变形）。
3. 在部署环境的 `reset()` 末尾增加闭环等待：监听 `/sensors_data_raw` 的 `joint_data.joint_q[-2:]`，待实测 `yaw/pitch` 误差 ≤ 0.015 rad 后再 `time.sleep(0.5)` 并返回 `self.get_obs(), info`（不要缩短 0.5s 等待）。
4. 验收：打印首步前实测 `joint_q[-2:]` 确认误差 < 1°，并输出一张「训练集 frame_index=0 头摄图 vs 仿真 reset() 第 0 帧头摄图」的左右对比图供我肉眼确认完全对齐。
```
