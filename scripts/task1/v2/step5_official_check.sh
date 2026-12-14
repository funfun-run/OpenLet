#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

checker=${OPENLET_CHECKER:?Set OPENLET_CHECKER to the official check_submission.py}
test -f "$checker"

docker rmi -f huofenghuang_task1:latest 2>/dev/null || true
if ss -ltn | grep -q ':11311 '; then
  echo "ERROR: Port 11311 is already in use!" >&2
  exit 1
fi

export OPENLET_FINAL_ZIP_BYTES
OPENLET_FINAL_ZIP_BYTES=$(stat -c %s '火凤凰_task1.zip')
export PYTHONUNBUFFERED=1

rc=0
python3 -u bounded.py python3 -u "$checker" '火凤凰_task1.zip' 2>&1 | tee check_submission.log || rc=$?
echo "CHECKER_EXIT=${rc}"
exit "${rc}"
