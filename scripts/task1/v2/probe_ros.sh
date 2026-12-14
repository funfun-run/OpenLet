#!/usr/bin/env bash
set -euo pipefail
ros_image=${OPENLET_ROS_IMAGE:-kuavo_opensource_mpc_wbc_img:0.6.1-gpu}
docker run --rm --network none --entrypoint /bin/bash "$ros_image" -c '
du -sh /opt/ros/noetic /opt/ros/noetic/lib /opt/ros/noetic/share /opt/ros/noetic/include
du -sh /opt/ros/noetic/lib/* 2>/dev/null | sort -hr | head -n 15
'
