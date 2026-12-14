#!/usr/bin/env bash
set -euo pipefail
ros_image=${OPENLET_ROS_IMAGE:-kuavo_opensource_mpc_wbc_img:0.6.1-gpu}
docker run --rm --network none --entrypoint /bin/bash "$ros_image" -c '
ldd /opt/ros/noetic/lib/python3/dist-packages/tf2_py/_tf2.so /usr/bin/gawk /bin/grep /opt/ros/noetic/lib/libtf2.so /opt/ros/noetic/lib/libroscpp.so /opt/ros/noetic/lib/librosconsole.so 2>/dev/null | awk "/=> \//{print \$3}" | sort -u
echo "---"
ls -la /usr/bin/gawk /usr/bin/awk /etc/alternatives/awk /usr/lib/locale/C.UTF-8 2>/dev/null || true
'
