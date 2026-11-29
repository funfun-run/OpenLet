# 团队成员与分支登记

> 规则：一人一分支，禁止多人共用；成员变更（加入/退出/转交）由队长更新本表并在队伍页面同步。
> 赛事限制：每队 1–5 人；同一赛季每人只能加入一支队伍。

| 成员 | ID / 拼音 | 个人分支 | 负责方向 | 加入日期 | 备注 |
| --- | --- | --- | --- | --- | --- |
| 队长 | `TBD` | `dev/TBD` | 集成、评测、提交 | `YYYY-MM-DD` | |
| 成员 | `TBD` | `dev/TBD` | 如 task1 ACT | `YYYY-MM-DD` | |
| 成员 | `TBD` | `dev/TBD` | 如 task2 VLA | `YYYY-MM-DD` | |
| 成员 | `TBD` | `dev/TBD` | 如 data / deploy | `YYYY-MM-DD` | |
| 成员 | `TBD` | `dev/TBD` | 如 task3 DP | `YYYY-MM-DD` | |

## 分支创建

```bash
bash scripts/setup_dev_env.sh <name>
```

创建后把分支名登记到上表。`<name>` 必须与表中 ID 一致。
