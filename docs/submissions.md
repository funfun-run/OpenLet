# 官方评测提交台账

> 每个任务每天 **3 次有效提交**。每次提交（含失败重试）都在此登记。
> 提交 tag 一旦推送不得移动；新提交 = 新版本号。

## 提交记录

| 日期 | 任务 | 提交人 | Git tag | 镜像 SHA256 | 本地分 | 官方分 | 结果 | 失败原因 / 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `YYYY-MM-DD` | task1 | `TBD` | `submission/2026w-task1-v1` | `TBD` | `TBD` | `TBD` | 成功 / 失败 | |
| 2026-12-15（归档日） | task1 · 5W | pqeos | 无团队 tag | `57147181b5a86e1929244fead4ed3c473907ab1d8dac09514d63dabb4b9d9e55` | — | **81.99** | 100/100 有效 | [双摄 ACT v2](../submissions/task1/v2/README.md) |

## 字段说明

- **Git tag**：对应 `release/*` 提交快照，格式 `submission/<season>-task<N>-v<M>`。
- **镜像 SHA256**：`sha256sum <队伍名>_task<N>.tar` 的结果。
- **本地分**：本地 100 回合评测均分，仅用于调试。
- **官方分**：官网评测结果；以平台为准。
- **失败原因**：`评测失败` 时的日志摘要（动作维度、超时、服务不可用等）。

## 提交前检查清单

- [ ] 已在 `release/*` 上完成 100 回合本地评测
- [ ] `deploy.yaml` 的 `pretrained_path` 为相对路径
- [ ] `eval_episodes=100`
- [ ] `max_episode_steps`：task1 ≤ 700，task2/3 ≤ 650
- [ ] zip 根目录只有 `.tar` 和 `run_with_gpu.sh`
- [ ] `IMAGE_NAME` / `CONTAINER_NAME` 已按 `队伍名或姓名_task<N>` 修改
- [ ] 官方 `check_submission.py` 自检通过
- [ ] 已打 tag 并记录镜像 SHA256
- [ ] 队伍状态正常，提交后不更换队伍
