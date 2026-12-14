# Task 1 双摄 ACT v2 实验记录

| 项目 | 冻结值 |
| --- | --- |
| 赛项 | 5W 零件取放拨杆 |
| 评测 | 天池官方 100 轮，81.99 / 100，100 轮有效 |
| 成绩分布 | 中位数 95.50，44 轮满分，66 轮三件全入盒并拨杆 |
| 评测种子配置 | `42`，实际回合扰动由官方评测器决定 |
| LeTools-Learning 提交 | `8647bc58770ef8e79ba9526334d25a2259d505f9` |
| LeRobot 子模块 | `a07f22e22ce88cddff1f6eddced9ea008fbfc37c` |
| 训练数据 | 官方 Task 1 LeRobot 双摄数据，原始 Git 版本 `a360ac704fef098d1745e420ec26c1cc90e68f5f`，500 条示范 |
| 80k 训练配置 SHA-256 | `090c75205620db9b67e4d4803dc237777f9ed2472435dbfde8a8d8e08fca2835` |
| 冻结部署配置 SHA-256 | `5bd73bfb9f803badca4f4163ab5301017f1c9cb663565d6e39a6c38ad84fd0e0` |
| 权重 SHA-256 | `9374e085adeab3be49009c88f971d33056662c0c07af18dc5f9e53443c4267d9` |
| 原始提交 ZIP | 4,710,391,101 字节，SHA-256 `bcdf2173ccad058ac643608eb3b10fe5178733c99ac68c0a0e81dce75d6c3170` |
| 原始镜像 TAR SHA-256 | `57147181b5a86e1929244fead4ed3c473907ab1d8dac09514d63dabb4b9d9e55` |
| 原始镜像 ID | `sha256:1739f121705a575b7f3bc40dd50505ddc398f01a5f09b566a68a6a3c257d5b62` |
| 团队备份分支 / 评测 tag | `dev/pqeos`。原始评测未关联本团队仓库的 tag |

成绩来自已完成的官方评测记录。冻结 ZIP 的历史容器验收包括直接调用镜像内 Python、清空 `PYTHONPATH` 后由 `/usr/bin/python3` 导入、`bash -li` 下 CUDA 前向，以及官方自动评测命令的帮助探针，四项均通过。原官方 checker 退出码为 `0`。本次团队备份的验证覆盖文件脱敏、配置和脚本静态解析及仓库检查。

参见 [Task 1 v2 复现说明](../../submissions/task1/v2/README.md)。
