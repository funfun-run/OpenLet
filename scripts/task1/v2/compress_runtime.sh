#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p work
source_env=${OPENLET_RUNTIME_ENV:?Set OPENLET_RUNTIME_ENV to the prepared letools environment}
site=./lib/python3.12/site-packages
all_excludes=(--exclude=__pycache__ --exclude='*.pyc' --exclude='*/__editable__*' --exclude='*/direct_url.json' --exclude='./conda-meta' --exclude='./include' --exclude='./share/doc' --exclude='./share/man' --exclude="$site/cmake" --exclude="$site/cmake-*.dist-info" --exclude="$site/tensorboard*" --exclude="$site/torch/include" --exclude="$site/triton/backends/amd" --exclude="$site/torch/test" --exclude="$site/torch/share/cmake" --exclude="$site/nvidia/*/include")
tar -C "$source_env" --format=posix --pax-option=delete=atime,delete=ctime --numeric-owner --owner=0 --group=0 "${all_excludes[@]}" --transform='flags=rh;s,^[.],root/letools-learning/myenv,' -cf - . | tee >(sha256sum > work/env.diffid) | pigz -5 -p 4 > work/env.tar.gz
wait
stat -c '%s %n' work/env.tar.gz
