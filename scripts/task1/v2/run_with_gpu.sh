#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "$0")"

IMAGE_NAME="huofenghuang_task1"
CONTAINER_NAME="huofenghuang_task1"
IMAGE_TAR="火凤凰_task1.tar"

if [ "$(docker ps -aq -f "name=^/${CONTAINER_NAME}$")" ]; then
    echo "Container exists. Removing..."
    docker rm -f "${CONTAINER_NAME}"
fi

if [ -f "$IMAGE_TAR" ]; then
    echo "Loading image from $IMAGE_TAR..."
    docker load -i "$IMAGE_TAR"
else
    echo "Error: $IMAGE_TAR not found!"
    exit 1
fi

DOCKER_COMMON_ARGS=(
    --gpus all
    --net=host
    --ulimit core=0:0
    -e ROS_MASTER_URI=http://127.0.0.1:11311
    -e ROS_IP=127.0.0.1
    --name "${CONTAINER_NAME}"
)

if [[ -t 0 && -t 1 ]]; then
    docker run "${DOCKER_COMMON_ARGS[@]}" -it "${IMAGE_NAME}" bash
else
    # OpenLET/eval has no TTY; keep the container alive for docker exec.
    docker run -d "${DOCKER_COMMON_ARGS[@]}" "${IMAGE_NAME}" tail -f /dev/null
    echo "Container ${CONTAINER_NAME} started in background."
fi
