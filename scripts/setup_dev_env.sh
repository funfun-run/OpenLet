#!/usr/bin/env bash
# 初始化本仓库的本地开发环境，并（可选）创建个人分支 dev/<name>。
#
# 用法：
#   bash scripts/setup_dev_env.sh            # 只配置 hooks / git 行为
#   bash scripts/setup_dev_env.sh alice      # 额外创建并切换到 dev/alice
set -Eeuo pipefail

repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "[setup] 当前目录不是 git 仓库，请先在仓库根目录执行。" >&2
  exit 1
}
cd "$repo_root"

git config core.hooksPath .githooks
git config pull.rebase true
git config push.default current
git config fetch.prune true
git config rerere.enabled true

chmod +x .githooks/pre-commit .githooks/pre-push .githooks/pre-merge-commit
chmod +x scripts/*.sh 2>/dev/null || true

echo "[setup] core.hooksPath = $(git config --get core.hooksPath)"
echo "[setup] 已启用本地 Git hooks（pre-commit / pre-push）。"

name="${1:-}"
if [[ -z "$name" ]]; then
  echo "[setup] 未指定成员名，仅完成配置。"
  echo "[setup] 创建个人分支：bash scripts/setup_dev_env.sh <name>"
  exit 0
fi

if [[ ! "$name" =~ ^[a-z0-9][a-z0-9._-]*$ ]]; then
  echo "[setup] 成员名只能包含小写字母、数字、点、下划线、短横线，且以字母/数字开头：$name" >&2
  exit 1
fi

if ! git show-ref --verify --quiet refs/heads/main; then
  echo "[setup] main 尚无提交，无法创建 dev/$name。" >&2
  echo "[setup] 请队长先完成基线提交（main 的首次 commit），再运行本脚本。" >&2
  exit 1
fi

if git show-ref --verify --quiet "refs/heads/dev/$name"; then
  git switch "dev/$name"
  echo "[setup] 已切换到现有分支 dev/$name"
else
  git switch -c "dev/$name" main
  echo "[setup] 已从 main 创建并切换到 dev/$name"
fi

echo "[setup] 分支规则：feat/$name/<topic> -> dev/$name -> release/* -> main"
