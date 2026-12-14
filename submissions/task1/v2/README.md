# Task 1 · 5W 零件取放拨杆 · 双摄 ACT v2

火凤凰队的 v2 在天池官方评测中取得 **81.99 / 100**。100 轮全部有效，中位数 95.50，44 轮满分，66 轮完成三件全入盒并拨杆。

| 每块预测动作数 | 每块实际执行步数 | 线上均分 |
| ---: | ---: | ---: |
| 50 | 10 | 70.81 |
| 50 | **20（v2）** | **81.99** |
| 50 | 25 | 69.59 |

在已测的三个配置中，部署执行 20 步表现最好。Colab 训练笔记本保留训练时的 `n_action_steps=10`。构建 v2 时将导出的 ACT 配置设为 `chunk_size=50`、`n_action_steps=20`，关闭时序集成，并关闭部署时重新下载视觉骨干权重。

## 部署约定

- 输入为原生 `(480, 640)` RGB 双摄 `head_cam_h` 和 `wrist_cam_r`，结合 18 维状态。评测动作由 ACT 前向产生。两路图像保留原生尺寸，模型不读取物体真值、场景随机种子或逐回合预置轨迹。
- SG100 右手为 18 维状态和动作的索引 `7:18`。送进训练处理器前把实测手指角度除以 `1.57`，动作经处理器反归一化后把同 11 维乘以 `1.57`。前 7 维右臂保持原单位。
- 训练数据采集头部俯仰为 **20°（`0.349066 rad`）**。部署设置 `head_init: [0.0, 0.349066]`。重置后最多等 4 秒检查实测俯仰至少 `0.34 rad`，再等待 `0.5 s` 并重新取观测。接口保留 `eval_episodes: 100` 和 `max_episode_steps: 700`。
- 官方的 `bash -li` 和直接调用 `/usr/bin/python3` 都要能导入 ROS。最终兼容层写入镜像环境、`letools_ros.pth` 及 bashrc/profile 启动钩子，并把 `/usr/bin/python3` 和 `/usr/bin/python` 链接到镜像内的 Python 3.12 环境。应用层同步补齐 `roslogging.py` 的 `findCaller` 兼容处理、PyAudio/PortAudio、`liblz4.so.1` 和 `configs/platform`。 [ROS Noetic 日志源码](https://github.com/ros/ros_comm/blob/noetic-devel/tools/rosgraph/src/rosgraph/roslogging.py)。

## 获取输入与复现

- [Colab 训练笔记本](../../../configs/task1/v2/openlet_task1_dual_act_v1.ipynb)固定 LeTools-Learning 和 LeRobot 子模块版本，默认从头开始。已有断点时改为 `RESUME=True`。
- 训练数据和 80k 推理权重在 ModelScope 私有数据集 `Pqeos666/openlet-task1-dual`。团队成员通过资源所有者申请访问，Colab 下载时按提示在本地安全输入令牌。
- 推理权重位置为 `checkpoints/dual_act_v1_080000/`。其中 `model.safetensors` 的 SHA-256 为 `9374e085adeab3be49009c88f971d33056662c0c07af18dc5f9e53443c4267d9`。
- [部署配置](../../../configs/task1/v2/deploy.yaml)和[部署边界](../../../policies/task1/v2/task1_dual_act_boundary.py)各自独立保存，构建时复制进镜像。

在隔离的 Linux amd64 构建环境中准备 Docker、NVIDIA 运行时、Python 3.12 运行环境、GNU tar、pigz、unzip，以及下列本地输入。环境变量的值由各成员在终端设置。

| 环境变量 | 内容 |
| --- | --- |
| `OPENLET_LETOOLS_REPO` | 固定提交 `8647bc58770ef8e79ba9526334d25a2259d505f9` 的 LeTools-Learning 工作区，含已初始化的 LeRobot 子模块 |
| `OPENLET_RUNTIME_ENV` | 已准备并验证的 letools Python 3.12 环境目录 |
| `OPENLET_ACT_80K_DIR` | 已解压的冻结 80k 权重、配置和处理器文件目录 |
| `OPENLET_WORKSPACE_ARCHIVE` | 含 `official_workspace` 目录的赛事仿真编译缓存归档，使用其 SDK、ROS 消息目录 |
| `OPENLET_PORTAUDIO_LIB_DIR` | 容器 ABI 对应的 `libportaudio.so*` |
| `OPENLET_PYAUDIO_DIR` | 适用于镜像 Python 3.12 的 `pyaudio` 包目录，含其扩展模块 |
| `OPENLET_LZ4_LIB_DIR` | Ubuntu Focal amd64 对应的 `liblz4.so.1` 及其链接目标 |
| `OPENLET_CHECKER` | 从赛事官方手册取得的 `check_submission.py` 文件 |
| `OPENLET_ROS_IMAGE` | 可选，默认 `kuavo_opensource_mpc_wbc_img:0.6.1-gpu` |
| `OPENLET_HOST_VOLUME` | 可选，WSL 下同时监控的宿主文件系统路径 |

从团队仓库根目录运行以下步骤。打包脚本会在隔离 Docker 环境内使用并替换 `huofenghuang_task1:latest` 标签。

```bash
cd scripts/task1/v2
bash step2_base_env.sh
bash step3_stage_app.sh
bash step4_pack_and_verify.sh
bash step6_patch_and_verify.sh
bash step5_official_check.sh
```

第 6 步向 ZIP 追加最终兼容层，并执行四项断网探针。第 5 步用官方 checker 验证补丁后的 ZIP。`run_with_gpu.sh` 在镜像提交中保持小写 ASCII 的镜像及容器名。`fix_focal_layout.py` 和两个 ROS 探针保留用于定向排查，常规流程的 Focal 路径修复已由第 2 步完成。构建产物和日志留在本地。

[实验和版本记录](../../../docs/experiments/2026-12-15-task1-dual-act-v2.md)保存冻结提交包的校验值及历史验收结果。
