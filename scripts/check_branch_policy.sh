#!/usr/bin/env bash
# 校验 PR/MR 的分支方向与命名，可在任意 CI 中作为必过检查。
#
# 用法：
#   bash scripts/check_branch_policy.sh <source-branch> <target-branch>
#
# 未传参数时自动读取常见 CI 环境变量：
#   GitHub Actions : GITHUB_HEAD_REF / GITHUB_BASE_REF
#   GitLab / Gitee : CI_MERGE_REQUEST_SOURCE_BRANCH_NAME / CI_MERGE_REQUEST_TARGET_BRANCH_NAME
set -Eeuo pipefail

source_branch="${1:-${GITHUB_HEAD_REF:-${CI_MERGE_REQUEST_SOURCE_BRANCH_NAME:-}}}"
target_branch="${2:-${GITHUB_BASE_REF:-${CI_MERGE_REQUEST_TARGET_BRANCH_NAME:-}}}"

fail() {
  printf '[branch-policy] 拒绝：%s\n' "$*" >&2
  exit 1
}

[[ -n "$source_branch" && -n "$target_branch" ]] || fail "缺少 source/target 分支。用法：bash scripts/check_branch_policy.sh <source> <target>"

source_branch="${source_branch#refs/heads/}"
target_branch="${target_branch#refs/heads/}"

member_re='[a-z0-9][a-z0-9._-]*'
topic_re='[a-z0-9][a-z0-9._-]*'

# 基础命名校验
if [[ ! "$source_branch" =~ ^(main|master|dev/.*|feat/.*|exp/.*|release/.*|hotfix/.*)$ ]]; then
  fail "source 分支命名不合规：$source_branch"
fi
if [[ ! "$target_branch" =~ ^(main|master|dev/.*|feat/.*|exp/.*|release/.*|hotfix/.*)$ ]]; then
  fail "target 分支命名不合规：$target_branch"
fi

[[ "$source_branch" != "$target_branch" ]] || fail "source 与 target 相同：$source_branch"

case "$target_branch" in
  main|master)
    if [[ "$source_branch" =~ ^release/[a-z0-9._-]+-task[0-9]+$ ]]; then
      :
    else
      fail "main 只接受 release/*-task<N> 的 PR（hotfix 先合入 release），当前来源：$source_branch"
    fi
    ;;

  dev/*)
    target_member="${target_branch#dev/}"
    [[ "$target_member" =~ ^${member_re}$ ]] || fail "个人分支命名不合规：$target_branch"

    if [[ "$source_branch" =~ ^(feat|exp)/([^/]+)/(.+)$ ]]; then
      source_member="${BASH_REMATCH[2]}"
      topic="${BASH_REMATCH[3]}"
      [[ "$source_member" == "$target_member" ]] || fail "跨成员 PR 被拒绝：$source_branch -> $target_branch"
      [[ "$topic" =~ ^${topic_re}$ ]] || fail "topic 命名不合规：$topic"
    else
      fail "dev/* 只接受 feat/<member>/<topic> 或 exp/<member>/<topic> 的 PR，当前来源：$source_branch"
    fi
    ;;

  release/*)
    [[ "$target_branch" =~ ^release/[a-z0-9._-]+-task[0-9]+$ ]] || fail "release 分支命名不合规：$target_branch"

    if [[ "$source_branch" =~ ^dev/${member_re}$ ]] ||
       [[ "$source_branch" =~ ^hotfix/${topic_re}$ ]]; then
      :
    else
      fail "release/* 只接受 dev/*、hotfix/* 的 PR（feat/exp 先回个人 dev），当前来源：$source_branch"
    fi
    ;;

  feat/*|exp/*)
    fail "不允许向个人 feat/exp 分支发 PR：$target_branch"
    ;;

  *)
    fail "不允许的 PR 目标分支：$target_branch"
    ;;
esac

printf '[branch-policy] 通过：%s -> %s\n' "$source_branch" "$target_branch"
