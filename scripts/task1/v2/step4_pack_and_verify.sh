#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"


rm -f work/app.tar.gz work/app.diffid '火凤凰_task1.zip' zip.sha256 runtime_verification.log

echo "=== 1. Creating app.tar.gz ==="
tar -C work/root \
  --format=posix \
  --pax-option=delete=atime,delete=ctime \
  --numeric-owner --owner=0 --group=0 \
  --exclude=__pycache__ \
  --exclude='*.pyc' \
  --exclude='*/__editable__*' \
  --exclude='*/direct_url.json' \
  --exclude='./opt/ros/noetic/include' \
  -cf - . | tee >(sha256sum > work/app.diffid) | pigz -5 -p 4 > work/app.tar.gz
wait

ls -lh work/app.tar.gz
cat work/app.diffid

echo "=== 2. Archiving image and zip ==="
python3 -u archive_image.py --base work/sim_focal_base.tar --output '火凤凰_task1.zip'

ZIP_BYTES=$(stat -c %s '火凤凰_task1.zip')
echo "ZIP_BYTES=${ZIP_BYTES}"
if [ "${ZIP_BYTES}" -ge 5000000000 ]; then
  echo "ERROR: ZIP size >= 5,000,000,000 bytes!" >&2
  exit 1
fi

sha256sum '火凤凰_task1.zip' > zip.sha256
cat zip.sha256

echo "=== 3. Loading image into Docker ==="
docker rmi -f huofenghuang_task1:latest 2>/dev/null || true
unzip -p '火凤凰_task1.zip' '火凤凰_task1.tar' | docker load

echo "=== 4. Running offline GPU verification ==="
docker run --rm -i --network none --gpus all --ulimit core=0:0 \
  --name huofenghuang_task1_runtime_probe \
  -e OPENBLAS_NUM_THREADS=1 \
  -e OMP_NUM_THREADS=1 \
  huofenghuang_task1:latest bash -c 'python -u -' < verify_image_runtime.py 2>&1 | tee runtime_verification.log

echo "=== DONE STEP 4 ==="
