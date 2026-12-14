#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"


echo "=== 1. Patching zip in-place ==="
python3 -u patch_env_and_paths.py

echo "=== 2. Loading patched image into Docker ==="
docker rmi -f huofenghuang_task1:latest 2>/dev/null || true
unzip -p '火凤凰_task1.zip' '火凤凰_task1.tar' | docker load

echo "=== 3. Probe 1: direct python (no bash) ==="
docker run --rm --network none --gpus all --ulimit core=0:0 \
  huofenghuang_task1:latest \
  /root/letools-learning/myenv/bin/python -u -c \
  "import os, rospy, rosbag, kuavo_deploy.src.scripts.script_auto_test as s; print('PROBE1_DIRECT_OK', s.__file__, os.environ.get('PYTHONPATH'))"

echo "=== 4. Probe 2: empty PYTHONPATH + /usr/bin/python3 symlink ==="
docker run --rm --network none --gpus all --ulimit core=0:0 \
  -e PYTHONPATH= \
  huofenghuang_task1:latest \
  /usr/bin/python3 -u -c \
  "import rospy, rosbag, kuavo_deploy.src.scripts.script_auto_test; print('PROBE2_EMPTY_PYTHONPATH_AND_USR_BIN_PYTHON3_OK')"

echo "=== 5. Probe 3: bash -li + full verify_image_runtime.py ==="
docker run --rm --network none --gpus all --ulimit core=0:0 \
  -v "$PWD/verify_image_runtime.py:/tmp/verify.py:ro" \
  -e OPENBLAS_NUM_THREADS=1 \
  -e OMP_NUM_THREADS=1 \
  huofenghuang_task1:latest \
  bash -li -c 'python -u /tmp/verify.py' 2>&1 | tee runtime_verification.log

echo "=== 6. Probe 4: exact official command form script_auto_test --help ==="
docker run --rm --network none --gpus all --ulimit core=0:0 \
  huofenghuang_task1:latest \
  bash -li -c 'python -u -m kuavo_deploy.src.scripts.script_auto_test --help'

echo "=== ALL 4 PROBES PASSED ==="
