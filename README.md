# OpenLET 具身智能挑战赛 · 团队仓库

> 赛事：**OpenLET 具身智能挑战赛（2026 冬季赛）**
> 官方主页：<https://openlet.openatom.tech/events/openlet>
> 官方手册离线副本：[docs/competition-manual.md](docs/competition-manual.md)（以官网最新版本为准）
>
> 本仓库的目标只有一个：**用端到端模型（VLA / ACT / Diffusion Policy）完成赛事任务并提交评测**。

## 目录

- [1. 赛事速览](#1-赛事速览)
- [2. 技术路线硬约束](#2-技术路线硬约束)
- [3. 分支模型：main 冻结](#3-分支模型main-冻结)
- [4. 日常开发流程](#4-日常开发流程)
- [5. 命名规范](#5-命名规范)
- [6. 代码与目录规范](#6-代码与目录规范)
- [7. 数据、权重与大文件](#7-数据权重与大文件)
- [8. 评测提交规范](#8-评测提交规范)
- [9. 禁止事项](#9-禁止事项)
- [10. 规则如何被强制执行](#10-规则如何被强制执行)
- [11. 快速开始](#11-快速开始)
- [12. 参考链接](#12-参考链接)
- [13. 规则变更](#13-规则变更)

---

## 1. 赛事速览

| 项目 | 内容 |
| --- | --- |
| 赛事 | OpenLET 具身智能挑战赛 / 具身数据操作挑战赛 |
| 赛季 | 2026 冬季赛：2026-09-29 至 2026-12-31 |
| 赛项 | **仅仿真赛**（真机赛计划 2027 春季开放，需先达到仿真解锁条件） |
| 队伍 | 1–5 人；同一赛季每人只能加入一支队伍；同单位可多队但成员不得重叠 |
| 提交 | 每个任务每天 **3 次有效提交**，无效提交不计次数 |
| 评分 | 每项任务满分 100；冬季只计仿真成绩 |
| 奖金池 | 50 万元（以官方公告为准） |
| 讨论群 | QQ 群 **1003220737**，备注“团队名称-个人姓名” |

### 三个任务

| # | 任务 | 操作形式 | 得分构成 | 超时规则 |
| --- | --- | --- | --- | --- |
| 1 | 零件取放拨杆 | 双手 + 黑漫灵巧手 | 抓取 30 + 放置 45 + 拨杆/送传送带 25 | 每秒 -0.5，上限 -10 |
| 2 | 双臂协同搬箱 | 双手 + 黑漫灵巧手 | 抓取 20 + 搬运 40 + 放传送带 30 + 全完成 10 | 每秒 -1，上限 -20 |
| 3 | 小件循环上料 | 单手 + 黑漫灵巧手 | 抓取 15 + 移动 45 + 放入 30 + 全完成 10 | 每秒 -1，上限 -20 |

### 官方基线

| 组件 | 仓库 | 分支 | 用途 |
| --- | --- | --- | --- |
| 基准代码 | [LejuRobotics/LeTools-Learning](https://github.com/LejuRobotics/LeTools-Learning) | `main` | 数据转换、DP/ACT 训练、部署推理 |
| 仿真器 | [LejuRobotics/kuavo-ros-opensource](https://github.com/LejuRobotics/kuavo-ros-opensource) | `opensource/openlet_embodied_ai_challenge_2026` | MuJoCo 仿真、数据采集、官方评分 |

> 基线仓库不 vendoring 进本仓库。版本以 commit SHA 形式记录在 [docs/environment.md](docs/environment.md)。

---

## 2. 技术路线硬约束

官方要求原文：

> 本赛事以 VLA（Vision-Language-Action）模型为主要技术路线，参赛作品须以模型驱动方式完成感知、决策与动作生成；仅依赖规则、脚本、硬编码或传统控制流程、未使用模型驱动方法的非模型驱动作品，不符合赛事要求。

### 2.1 合规路线

- ✅ **VLA**：视觉-语言-动作模型（如 Lingbot-VLA、KUAVO-VLA、OpenVLA / π0 类方法）
- ✅ **ACT**：Action Chunking Transformer
- ✅ **Diffusion Policy（DP）**：扩散策略
- ✅ **组合方案**：如 VLA 骨干 + diffusion / flow-matching action head
- ✅ 官方训练框架支持的其它端到端模仿学习策略（需在 PR 中说明）

> 官方主推 VLA；ACT/DP 是官方框架自带的训练路线，可作为基线或最终方案。若官方规则更新，以官网为准。

### 2.2 判定标准

一个方案要算“模型驱动”，必须同时满足：

1. **动作来源**：最终执行的动作由学习到的模型权重前向推理产生，而不是由人工规则、状态机或传统规划器直接给出。
2. **输入合法**：只使用部署时可获得的观测（相机图像、关节状态、末端/灵巧手状态、任务指令等），不得读取仿真器特权信息（ground truth 位姿、成功标志、场景随机种子、物体真值等）。
3. **无逐回合硬编码**：不得根据 `episode_id`、`task_id`、场景编号切换到预置脚本或预置轨迹。
4. **无人在回路**：评测推理期间不得人工遥操作、人工确认或外部干预。

### 2.3 允许的辅助组件

以下组件不视为违规，但不得承担任务决策：

- 数据采集、rosbag → LeRobot 转换、数据清洗与归一化
- 动作限幅、关节限位、低层 PD/位置跟踪（执行器安全层）
- 图像预处理、时序平滑、模型集成/加权
- 传统方法用于**辅助**（如数据标注、可视化、失败分析），且不进入最终动作链路

### 2.4 外部资源

允许使用公开预训练模型、公开数据和预训练权重，但必须：

- 在 [docs/external-resources.md](docs/external-resources.md) 登记来源、许可证、用途、是否进入最终提交；
- 提交时按官方要求保留来源说明；
- 评测容器按**离线**设计，推理阶段不得依赖未声明的外部网络服务。

---

## 3. 分支模型：main 冻结

> **主分支冻结**：`main` 只保存基线快照和最终提交快照，任何成员不得直接向 `main` 提交或推送。
> **成员独立分支**：每位成员拥有长期个人分支 `dev/<member>`，日常开发在自己的分支内完成。
> **不使用 fork 工作流**：所有成员在同一个仓库内协作，保证提交历史、评测记录和台账集中可查。

### 3.1 分支职责

| 分支 | 用途 | 从哪来 | 合并到 | 生命周期 | 写入权限 |
| --- | --- | --- | --- | --- | --- |
| `main` | 冻结基线与赛季最终快照 | — | — | 永久 | **仅队长**，且仅在赛季收尾从 `release/*` 合并 |
| `dev/<member>` | 成员个人集成分支 | `main`（每人一次） | `release/*` | 全程 | 仅本人 |
| `feat/<member>/<topic>` | 单个功能/改进 | `dev/<member>` | `dev/<member>` | 短期，合并后删除 | 仅本人 |
| `exp/<member>/<topic>` | 可能不合并的实验 | `dev/<member>` | `dev/<member>`（可选） | 短期 | 仅本人 |
| `release/<season>-task<N>` | 评测/提交集成分支 | `main` | `main`（仅队长） | 一个评测周期 | 队长 + 评审人 |
| `hotfix/<topic>` | 紧急修复 | `release/*` 或 `main` | `release/*` → `main` | 短期 | 提出人 + 评审人 |

### 3.2 合并方向

```
main (冻结，仅赛季收尾更新)
 ├─ dev/alice ── feat/alice/act-train ──┐
 ├─ dev/bob   ── feat/bob/vla-finetune ─┤
 └─ dev/carol ── exp/carol/dp-aug ──────┤
                                        ▼
                         release/2026w-task1 ──tag submission/2026w-task1-v1──▶ 镜像提交
                                        │
                                        └──(赛季收尾 PR)──▶ main
```

固定方向，不得逆向或跨级：

1. `feat/*` / `exp/*` → `dev/<member>`：**Squash merge**
2. `dev/<member>` → `release/*`：**Merge commit（`--no-ff`）**，PR + 1 人评审
3. `release/*` → `main`：**Merge commit（`--no-ff`）**，仅赛季收尾，PR + 评审，仅队长合并
4. `hotfix/*` → `release/*` → `main`：PR + 评审

禁止：

- `dev/a` 直接合并到 `dev/b`（跨成员代码只能进 `release/*`，或 `git cherry-pick -x` 并注明来源）
- 从 `feat/*` 直接合并到 `release/*` 或 `main`（必须先回到个人 `dev/*`）
- 对 `main`、`dev/*`、`release/*` 做 rebase 或 force push
- 删除 `main`、`dev/*`、`release/*` 分支

### 3.3 PR 规则

| PR 目标 | 来源 | 评审要求 | 合并方式 |
| --- | --- | --- | --- |
| `dev/<member>` | `feat/<member>/*`、`exp/<member>/*` | 本人可自审；若改动共享路径（`scripts/`、`.githooks/`、`configs/`、`deploy/`、`common/`）需另 1 人评审 | Squash |
| `release/*` | `dev/<member>`、`hotfix/*` | 队长或指定评审人 1 人 | Merge `--no-ff` |
| `main` | `release/*` | 队长 + 1 名成员 | 仅赛季收尾；Merge `--no-ff` |

PR 描述必须包含：

```markdown
## 变更内容
## 影响范围（任务 1/2/3、训练/部署/数据）
## 测试方式与结果（命令、配置、分数/指标）
## 合规性声明（模型驱动；未使用特权信息；无逐回合硬编码）
## 关联 Issue / 实验记录
```

PR 约定：一个 PR 只做一件事；尽量 ≤ 400 行 diff；不要混入格式化改动。

---

## 4. 日常开发流程

### 4.1 一次性初始化

> 仓库首次创建时，由队长先在 `main` 完成基线提交（`git add . && git commit -m "chore: baseline"`），之后 `main` 冻结。

```bash
git clone <本仓库地址> OpenLet
cd OpenLet
bash scripts/setup_dev_env.sh <你的名字拼音>   # 例如 alice
```

该脚本会：启用 `.githooks`、配置 pull/push 默认行为、创建并切换到 `dev/<name>`。

### 4.2 开发一个功能

```bash
# 1. 回到个人分支并同步
git switch dev/<name>
git pull --ff-only

# 2. 开功能分支
git switch -c feat/<name>/<topic>

# 3. 小步提交
git add <files>
git commit -m "feat(task1): add ACT training config for dual-arm pick"

# 4. 推送并开 PR 到 dev/<name>
git push -u origin feat/<name>/<topic>
```

合并后清理：

```bash
git switch dev/<name>
git pull --ff-only
git branch -d feat/<name>/<topic>
git push origin --delete feat/<name>/<topic>
```

### 4.3 集成与提交

```bash
# 1. 队长从 main 创建评测集成分支并推送（每个任务一条）
git switch main && git pull --ff-only
git switch -c release/2026w-task1
git push -u origin release/2026w-task1

# 2. 在平台上开 PR，把选定的 dev/<member> 合入 release，跑本地评测

# 3. 每次正式提交：在 release 的具体 commit 上打 tag，构建镜像并上传
git switch release/2026w-task1 && git pull --ff-only
git tag -a submission/2026w-task1-v1 -m "task1 official submission v1"
git push origin submission/2026w-task1-v1

# 4. 赛季收尾：开 release/* -> main 的 PR
#    队长 + 1 名成员 approve 后，由队长在平台合并（不要本地直推 main）
```

> `main` 在赛季内保持冻结；日常提交只更新 `release/*` 和 submission tag，不合并到 `main`。
> `OPENLET_ALLOW_MAIN_PUSH=1` 仅用于**首次基线推送**或平台故障时的紧急操作，使用前必须在群里公告。

### 4.4 基线更新

官方基线仓库更新时：

1. 队长在 Issue 中公告新的 commit SHA，并更新 `docs/environment.md`；
2. 成员在自己分支执行 `git merge main`（不要 rebase 共享分支）；
3. 重新跑本地评测，确认无回归后再进入 `release/*`。

---

## 5. 命名规范

### 5.1 分支

| 类型 | 格式 | 示例 |
| --- | --- | --- |
| 个人集成分支 | `dev/<member>` | `dev/alice` |
| 功能分支 | `feat/<member>/<topic>` | `feat/alice/act-train` |
| 实验分支 | `exp/<member>/<topic>` | `exp/bob/vla-lora` |
| 评测分支 | `release/<season>-task<N>` | `release/2026w-task2` |
| 紧急修复 | `hotfix/<topic>` | `hotfix/deploy-shape` |

`<member>`：小写拼音或英文 ID（`^[a-z0-9][a-z0-9._-]*$`），全队唯一。
`<topic>`：小写、短横线分隔，2–5 个词。

### 5.2 提交信息

采用 Conventional Commits：

```
<type>(<scope>): <subject>

<body: 为什么改、怎么验证>

<footer: 关联 Issue / PR>
```

| type | 用途 |
| --- | --- |
| `feat` | 新功能 / 新策略 |
| `fix` | 修复 bug |
| `exp` | 实验性改动（可能不合并） |
| `data` | 数据转换、数据集配置 |
| `train` | 训练脚本、超参、配置 |
| `deploy` | 推理/部署/打包 |
| `refactor` | 重构（不改行为） |
| `perf` | 性能优化 |
| `test` | 测试 |
| `docs` | 文档 |
| `chore` | 构建、依赖、杂项 |

`scope` 建议：`task1`、`task2`、`task3`、`policy`、`train`、`data`、`deploy`、`sim`、`ci`、`docs`。

示例：

```
feat(task1): add ACT baseline training config

- use 200 episodes from the official LeRobot dataset
- image keys: head_cam_h + wrist_cam_r
- verified 100 eval episodes locally, score 62.5

Refs #12
```

要求：subject ≤ 72 字符、祈使句、不要写“update”“fix bug”这类无信息内容；非平凡改动必须写 body 和验证方式。

### 5.3 Tag

| 格式 | 示例 | 说明 |
| --- | --- | --- |
| `submission/<season>-task<N>-v<M>` | `submission/2026w-task1-v1` | 每次正式提交对应一个 tag |
| `baseline/<date>` | `baseline/2026-11-29` | 基线快照（可选） |

Tag 一旦推送不得移动或删除；新提交 = 新版本号。

---

## 6. 代码与目录规范

### 6.1 推荐目录

```
OpenLet/
├── README.md
├── docs/                 # 规则、手册、环境、台账
├── scripts/              # 环境初始化、策略检查、提交辅助
├── policies/             # 自研策略/模型封装（按任务或算法分）
├── configs/              # 训练/部署 YAML（只用相对路径）
├── tools/                # 数据转换、评估、可视化
├── tests/                # 单测/回归测试
└── submissions/          # 提交清单与校验记录（不含镜像）
```

> 官方基线代码不在本仓库内；本仓库保存团队改动、配置、脚本和记录。

### 6.2 Python

- 遵循 PEP 8；公共函数必须带类型提示。
- 配置使用 `dataclass` 或 `pydantic`，不要散落魔法数字。
- CLI 使用 `argparse` / `click`，提供 `--help`。
- 新依赖必须固定版本（`requirements.txt` / `conda env export`），并在 PR 中说明。
- 以官方容器环境为准（Ubuntu 20.04 + ROS Noetic + MuJoCo），不要擅自升级系统 ROS/Python。
- 日志使用项目统一 logger；不要用 `print` 刷屏。

### 6.3 C++

- C++17；RAII、智能指针；ROS Noetic 惯用写法。
- 遵循 catkin 构建规范（ROS Noetic）；不要修改官方仿真器评分逻辑。

### 6.4 配置

- 所有路径使用**相对项目根目录**的路径，禁止 `/home/<user>/...` 绝对路径（官方打包明确要求）。
- `deploy.yaml` 至少检查：
  - `pretrained_path` 相对路径，例如 `outputs/train/<run>/checkpoints/<step>/pretrained_model`
  - `eval_episodes: 100`
  - `max_episode_steps`：任务一 ≤ 700，任务二/三 ≤ 650
  - `env.5w_base_move` 与动作维度匹配（部署端 18 维 vs 数据 21 维）
- 禁止在配置中写密钥、token、个人绝对路径。

### 6.5 实验记录

每次训练/评测至少记录：

- git commit SHA、分支、tag
- 训练配置 hash、随机种子
- 数据集版本/SHA256
- checkpoint 路径与 SHA256
- 本地评测命令、回合数、分数、失败分析

记录写入 `docs/experiments/<date>-<topic>.md`（可后补），不要把大日志提交进 git。

---

## 7. 数据、权重与大文件

**一律不进 git**：

- 数据集、rosbag、LeRobot 视频/parquet
- 模型权重（`.pt`、`.pth`、`.ckpt`、`.safetensors`、`.onnx`）
- Docker 镜像 tar、提交 zip
- `outputs/`、`runs/`、`wandb/`、日志

存放方式：

- 团队 OSS / NAS / 共享盘，路径与 SHA256 记录在 `docs/environment.md` 和实验记录中；
- 如需版本化大数据，使用 DVC 或对象存储，不使用 Git LFS 承载权重；
- 提交镜像通过 `docker save` 生成，不进仓库。

`.gitignore` 已覆盖常见大文件；pre-commit 还会拦截超过 20 MB 的文件（可用 `OPENLET_MAX_FILE_MB` 调整）。

---

## 8. 评测提交规范

### 8.1 提交物

最终提交为 **zip**，根目录只能有两个文件：

```
<队伍名或姓名>_task<N>.zip
├── <队伍名或姓名>_task<N>.tar     # docker save 导出的镜像
└── run_with_gpu.sh                # IMAGE_NAME / CONTAINER_NAME 同步改名
```

要求：

- `IMAGE_NAME`、`CONTAINER_NAME` 与 tar/zip 名称一致；
- `deploy.yaml` 使用相对路径，`eval_episodes=100`，`max_episode_steps` 符合任务限制；
- 容器评测时离线可运行，不依赖个人机器路径或外部服务；
- 提交前用官方 `check_submission.py` 自检（见手册“提交前作品自检脚本”）。

### 8.2 提交流程

1. 从 `release/*` 构建镜像并本地自检；
2. 记录镜像 SHA256、配置、git SHA；
3. 在 `release/*` 对应 commit 打 tag `submission/<season>-task<N>-v<M>`；
4. 上传官网，确认“评测任务创建 → 评测成功 → 成绩归属正确 → 榜单可见”；
5. 24 小时内由提交人或队长在对应 `release/*` 更新 [docs/submissions.md](docs/submissions.md)：日期、任务、提交人、tag、镜像 SHA256、本地分、官方分、结果、失败原因（台账随 release 在赛季收尾合入 `main`）；
6. 失败重试也登记，便于复盘。

### 8.3 提交纪律

- 每任务每天只有 **3 次有效提交**，先本地充分验证，不要拿官方评测当调参工具；
- 提交并出分后不要更换队伍（官方规则：更换队伍会导致成绩作废）；
- 本地分数只用于调试，最终以官网评测为准；
- 提交 tag 对应的代码不得再改动；需要改动就开新版本。

---

## 9. 禁止事项

以下行为直接违反本仓库规则，PR 会被拒绝，必要时回滚：

1. 直接向 `main` commit / push，或 force push / 删除 `main`。
2. 对 `dev/*`、`release/*` 做 force push 或删除。
3. 使用 `git commit --no-verify` / `git push --no-verify` 绕过 hooks（队长书面同意除外）。
4. 提交数据集、权重、镜像、zip、密钥、token、个人绝对路径。
5. 在最终方案中使用规则、状态机、硬编码轨迹、纯传统控制/规划直接生成动作。
6. 推理时读取仿真器特权状态（物体真值、成功标志、随机种子等）。
7. 按 episode/task 编号切换到预置脚本或预置轨迹。
8. 评测期间人工遥操作或人在回路。
9. 修改官方评测脚本、成功判据、评分逻辑，或利用仿真器 bug 刷分。
10. 使用未声明的外部模型/数据/网络服务。
11. 跨成员直接合并个人分支，或把未评审代码直接放进 `release/*`。
12. 提交后移动/删除 submission tag，或篡改提交台账。

---

## 10. 规则如何被强制执行

规则分三层：**本地 hook → 远端分支保护 → CI 检查**。任何一层都不能单独依赖。

### 10.1 本地 Git hooks（已随仓库提供）

| Hook | 行为 |
| --- | --- |
| `.githooks/pre-commit` | 禁止在 `main` 上提交（首次基线提交除外）；拦截 >20 MB 文件；拦截密钥/证书类文件 |
| `.githooks/pre-push` | 禁止推送 `main`（仅首次基线/紧急操作可用 `OPENLET_ALLOW_MAIN_PUSH=1`）；禁止删除 `main`/`dev/*`/`release/*`；禁止对 `dev/*`、`release/*` 非快进推送 |
| `.githooks/pre-merge-commit` | 禁止在本地把分支合并进 `main`；`main` 只能通过平台 PR 更新 |

启用：

```bash
bash scripts/setup_dev_env.sh <name>
# 或手动
git config core.hooksPath .githooks
```

> hooks 是本地约束，成员仍可用 `--no-verify` 绕过；真正的闸门是远端分支保护。

### 10.2 远端分支保护（必须在托管平台配置）

仓库托管后（AtomGit / GitHub / Gitee 均可），在仓库设置中配置：

| 分支 | 保护项 |
| --- | --- |
| `main` | 禁止直接 push；禁止 force push；禁止删除；必须 PR；至少 1 人 approve；要求 CI 通过；管理员同样受限 |
| `dev/*` | 禁止 force push；禁止删除；只允许对应成员 push（平台支持时） |
| `release/*` | 禁止 force push；禁止删除；必须 PR；至少 1 人 approve |

官方社区仓库在 AtomGit：<https://atomgit.com/OpenLET>。若使用 GitHub/Gitee，对应位置为
`Settings → Branches → Branch protection rules` / `管理 → 分支设置`。

> 先完成 `main` 的基线提交并推送，再开启保护；否则首次推送会被保护规则挡住。

### 10.3 CI 策略检查

`scripts/check_branch_policy.sh` 可在任意 CI 中运行：

```bash
bash scripts/check_branch_policy.sh "<source-branch>" "<target-branch>"
```

规则：

- 目标 `main`：来源必须是 `release/*`，且仅用于赛季收尾（hotfix 先合入 `release/*`）
- 目标 `dev/<member>`：来源必须是 `feat/<member>/*` 或 `exp/<member>/*`
- 目标 `release/*`：来源必须是 `dev/*` 或 `hotfix/*`（`feat/*`、`exp/*` 先合回个人 `dev/*`）
- 其它目标：拒绝

CI 环境变量映射：

| 平台 | source | target |
| --- | --- | --- |
| GitHub Actions | `GITHUB_HEAD_REF` | `GITHUB_BASE_REF` |
| GitLab / Gitee | `CI_MERGE_REQUEST_SOURCE_BRANCH_NAME` | `CI_MERGE_REQUEST_TARGET_BRANCH_NAME` |
| 其它 | 命令行参数 | 命令行参数 |

把该脚本作为 PR/MR 的必过检查项，并在分支保护中设为 required status check。

---

## 11. 快速开始

> 首次创建仓库：队长先在 `main` 提交基线（`git add . && git commit -m "chore: baseline"`），之后 `main` 冻结。

```bash
# 1. 克隆并初始化
git clone <本仓库地址> OpenLet
cd OpenLet
bash scripts/setup_dev_env.sh <name>

# 2. 检查 hooks 是否生效
git config --get core.hooksPath        # 应输出 .githooks

# 3. 创建第一个功能分支
git switch -c feat/<name>/hello-model

# 4. 提交前自检
git status
git diff --cached
```

官方环境（仿真器 / Docker / 基线代码）按 [docs/competition-manual.md](docs/competition-manual.md) 的“安装训练指南”执行；版本记录到 [docs/environment.md](docs/environment.md)。

---

## 12. 参考链接

| 资源 | 链接 |
| --- | --- |
| 赛事主页 | <https://openlet.openatom.tech/events/openlet> |
| 赛事资料 | <https://openlet.openatom.tech/events/challenge-cup> |
| 官方手册（离线） | [docs/competition-manual.md](docs/competition-manual.md) |
| 基准代码 | <https://github.com/LejuRobotics/LeTools-Learning> |
| 仿真器 | <https://github.com/LejuRobotics/kuavo-ros-opensource> |
| 官方社区 | <https://atomgit.com/OpenLET> |
| 数据集 | 赛事页“赛事数据”入口（LeRobot 格式） |
| 讨论群 | QQ 1003220737 |

团队内部文档：

- [成员与分支登记](docs/team.md)
- [环境与版本锁定](docs/environment.md)
- [外部模型/数据登记](docs/external-resources.md)
- [提交台账](docs/submissions.md)
- [头部相机角度对齐排坑指南](docs/guides/head-camera-alignment.md)
- [手臂与末端手部偏移排坑指南](docs/guides/arm-and-hand-offset.md)
- [4Pro 与 5W Task3 实验复盘](docs/guides/task3-training-and-runtime-lessons.md)

---

## 13. 规则变更

- 本文件的修改属于仓库规则变更，必须走 PR 到 `main`，由队长合并，并在 PR 中说明原因和生效日期。
- 规则与官方赛事规则冲突时，**以官方规则为准**；发现冲突应立即开 Issue 并更新本文件。
- 规则版本记录：

| 日期 | 版本 | 变更 |
| --- | --- | --- |
| 2026-11-29 | v1.0 | 初始规则：main 冻结、成员独立分支、端到端模型约束、提交台账 |

## License / 许可证

Project-owned original material: [MIT + NO CLAUDE (MITNC-1.0)](LICENSE). See [license scope](LICENSE-SCOPE.md) for exclusions, third-party terms, and prior grants.
