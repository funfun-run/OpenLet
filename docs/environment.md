# 环境与版本锁定

> 只记录可公开的版本信息；禁止写入 token、密钥、内网地址。
> 每次官方基线更新或环境重建后更新本文件。

## 1. 官方基线

| 组件 | 仓库 | 分支 | Commit SHA（填写） | 拉取日期 |
| --- | --- | --- | --- | --- |
| LeTools-Learning | https://github.com/LejuRobotics/LeTools-Learning | `main` | `TBD` | `YYYY-MM-DD` |
| kuavo-ros-opensource | https://github.com/LejuRobotics/kuavo-ros-opensource | `opensource/openlet_embodied_ai_challenge_2026` | `TBD` | `YYYY-MM-DD` |

本地目录约定（不提交）：

```bash
~/kuavo-workspace/kuavo-ros-opensource
~/workspace/LeTools-Learning
```

## 2. 仿真环境

| 项 | 值 |
| --- | --- |
| 宿主机 | Ubuntu 22.04 / 24.04 amd64 |
| Docker Engine | `TBD` |
| Docker Compose | `TBD` |
| NVIDIA Driver | `TBD` |
| NVIDIA Container Toolkit | `TBD` |
| 容器镜像 | `kuavo_opensource_mpc_wbc_img:0.6.1-gpu` |
| 镜像 ID | `TBD` |
| ROS | Noetic |
| MuJoCo | 3.2.3 |

官方交付包 SHA256：

```text
e550d6858e26fcfbf4910fde79897a812ba5c7cce80c879a28091beda126c194  kuavo-runtime-delivery-clean-20260923.zip
```

## 3. 训练环境

| 项 | 值 |
| --- | --- |
| Conda env | `letools` |
| Python | `TBD` |
| PyTorch | `TBD` |
| CUDA（容器内） | `TBD` |
| LeRobot | `TBD` |
| kuavo_humanoid_sdk | `TBD` |

## 4. 数据集

| 数据集 | 版本 / SHA256 | 存放位置 | 用途 |
| --- | --- | --- | --- |
| 官方 LeRobot 数据 | `TBD` | 团队 OSS / NAS | task1/2/3 训练 |
| 自采数据 | `TBD` | 团队 OSS / NAS | 补充训练（需登记来源） |

## 5. 模型权重

| 任务 | 策略 | Checkpoint 路径 | SHA256 | 训练 Git SHA |
| --- | --- | --- | --- | --- |
| task1 | `ACT` | `TBD` | `TBD` | `TBD` |
| task2 | `TBD` | `TBD` | `TBD` | `TBD` |
| task3 | `TBD` | `TBD` | `TBD` | `TBD` |

## 6. 复现命令

```bash
# 仿真器
cd ~/kuavo-workspace/kuavo-ros-opensource
./run-scene1.sh setup
./run-scene1.sh build -j2
./run-scene1.sh model <model-name>

# 训练 / 评测（以 LeTools-Learning README 为准）
cd ~/workspace/LeTools-Learning
# ...
```
