# 外部模型 / 数据 / 代码登记

> 赛事允许使用公开模型、数据和预训练资源，但提交时需保留来源说明。
> 任何进入最终提交的外部资源都必须在本表登记；未登记的资源不得用于提交。

| 名称 | 类型 | 来源 URL | 许可证 | 用途 | 是否进入最终提交 | 登记人 | 日期 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 示例：Lingbot-VLA | 模型 | `TBD` | `TBD` | 初始化 / 微调 | 是 | `TBD` | `YYYY-MM-DD` |
| 示例：官方 LeRobot 数据 | 数据 | 赛事数据页 | 官方赛事许可 | 训练 | 是（训练数据） | `TBD` | `YYYY-MM-DD` |


| Task 1 v2 LeTools-Learning | 官方部署框架 | [LejuRobotics/LeTools-Learning](https://github.com/LejuRobotics/LeTools-Learning/tree/8647bc58770ef8e79ba9526334d25a2259d505f9) | GPL-3.0，见上游 LICENSE | 训练与容器内观测/动作接口 | 是 | pqeos | 2026-12-15 |
| Task 1 v2 LeRobot | 训练和推理框架 | [固定子模块提交](https://github.com/huggingface/lerobot/tree/a07f22e22ce88cddff1f6eddced9ea008fbfc37c) | Apache-2.0，见子模块 LICENSE | ACT、预处理及后处理 | 是 | pqeos | 2026-12-15 |
| Task 1 官方双摄示范 | 数据 | [OpenLET 官方数据仓库](https://gitcode.com/OpenLET/Embodied-Data-Manipulation-Challenge) | 按赛事数据授权 | 训练双摄 ACT，私有中转库 Pqeos666/openlet-task1-dual | 仅用于训练 | pqeos | 2026-12-15 |
| Task 1 ResNet18 ImageNet 预训练 | 初始化权重 | [TorchVision ResNet18](https://docs.pytorch.org/vision/stable/models/generated/torchvision.models.resnet18.html) | 权重与训练数据按上游条款 | `IMAGENET1K_V1` 视觉骨干初始化 | 随 ACT 学习参数进入 | pqeos | 2026-12-15 |
| Task 1 官方 ROS / 仿真运行时 | 运行环境 | [LejuRobotics/kuavo-ros-opensource](https://github.com/LejuRobotics/kuavo-ros-opensource) | 按官方分发包及对应组件许可 | 官方 Python SDK、ROS 消息和运行库 | SDK 与必要库进入 | pqeos | 2026-12-15 |

## 登记要求

- **模型**：名称、版本/commit、权重来源、许可证、是否商用允许、是否进入最终镜像。
- **数据**：来源、采集方式、许可证、是否含个人/敏感信息、预处理脚本。
- **代码**：仓库 URL、commit SHA、许可证、引入方式（依赖 / 复制 / patch）。
- 推理阶段不得依赖未声明的外部网络服务。
