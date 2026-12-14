#!/usr/bin/env bash
set -euo pipefail
ros_image=${OPENLET_ROS_IMAGE:-kuavo_opensource_mpc_wbc_img:0.6.1-gpu}
cd -- "$(dirname -- "$0")"
team_repo=$(cd ../../.. && pwd)
repo=${OPENLET_LETOOLS_REPO:?Set OPENLET_LETOOLS_REPO}
weights=${OPENLET_ACT_80K_DIR:?Set OPENLET_ACT_80K_DIR}
workspace=${OPENLET_WORKSPACE_ARCHIVE:?Set OPENLET_WORKSPACE_ARCHIVE}
portaudio_lib=${OPENLET_PORTAUDIO_LIB_DIR:?Set OPENLET_PORTAUDIO_LIB_DIR}
pyaudio_dir=${OPENLET_PYAUDIO_DIR:?Set OPENLET_PYAUDIO_DIR}
lz4_lib=${OPENLET_LZ4_LIB_DIR:?Set OPENLET_LZ4_LIB_DIR}
test -d "$repo/configs/platform"
test -f "$pyaudio_dir/__init__.py"
test -f "$lz4_lib/liblz4.so.1"
test -f "$workspace"
model_hash=$(sha256sum "$weights/model.safetensors")
if [[ ${model_hash%% *} != 9374e085adeab3be49009c88f971d33056662c0c07af18dc5f9e53443c4267d9 ]]; then
    echo "The model is not the frozen 80k Task 1 checkpoint" >&2
    exit 1
fi

rm -rf work/root
mkdir -p work/root/etc/profile.d work/root/usr/bin work/root/usr/lib/locale work/root/usr/lib/x86_64-linux-gnu work/root/root/letools-learning/vendor work/root/var/log/kuavo_humanoid_sdk work/root/tmp
chmod 1777 work/root/tmp

echo "1. Extracting /opt/ros/noetic and system compatibility libs from ${ros_image}..."
docker run --rm --network none --entrypoint /bin/bash "$ros_image" -c '
cd /
tar -cf - \
  --exclude="opt/ros/noetic/include" \
  --exclude="opt/ros/noetic/share/doc" \
  --exclude="opt/ros/noetic/lib/plotjuggler*" \
  --exclude="opt/ros/noetic/lib/librviz*" \
  --exclude="opt/ros/noetic/lib/*.a" \
  opt/ros/noetic \
  usr/lib/locale/C.UTF-8 \
  usr/bin/mawk \
  usr/lib/x86_64-linux-gnu/libapr-1.so* \
  usr/lib/x86_64-linux-gnu/libaprutil-1.so* \
  usr/lib/x86_64-linux-gnu/libboost_chrono.so.1.71.0 \
  usr/lib/x86_64-linux-gnu/libboost_filesystem.so.1.71.0 \
  usr/lib/x86_64-linux-gnu/libboost_regex.so.1.71.0 \
  usr/lib/x86_64-linux-gnu/libboost_thread.so.1.71.0 \
  usr/lib/x86_64-linux-gnu/libconsole_bridge.so.0.4* \
  usr/lib/x86_64-linux-gnu/libicudata.so.66* \
  usr/lib/x86_64-linux-gnu/libicui18n.so.66* \
  usr/lib/x86_64-linux-gnu/libicuuc.so.66* \
  usr/lib/x86_64-linux-gnu/liblog4cxx.so.10* \
  usr/lib/x86_64-linux-gnu/libpcre.so.3* \
  usr/lib/x86_64-linux-gnu/libpython3.8.so.1*
' | tar -C work/root -xf -
cp -a work/root/usr/bin/mawk work/root/usr/bin/awk
cp -a "$portaudio_lib"/libportaudio.so* work/root/usr/lib/x86_64-linux-gnu/
cp -a "$lz4_lib"/liblz4.so.1* work/root/usr/lib/x86_64-linux-gnu/
mkdir -p work/root/root/letools-learning/vendor/pyaudio
cp -a "$pyaudio_dir"/. work/root/root/letools-learning/vendor/pyaudio/

cat > work/root/etc/profile.d/letools.sh <<'EOF'
export PATH=/root/letools-learning/myenv/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PYTHONPATH=/root/letools-learning:/root/letools-learning/vendor:/root/letools-learning/third_party/lerobot/src:/opt/ros/noetic/lib/python3/dist-packages
export LD_LIBRARY_PATH=/opt/ros/noetic/lib:/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}
export LANG=C.UTF-8 LC_ALL=C.UTF-8
export HF_HUB_OFFLINE=1 HF_DATASETS_OFFLINE=1 PYTHONNOUSERSITE=1 PYTHONDONTWRITEBYTECODE=1
export ROS_MASTER_URI="${ROS_MASTER_URI:-http://127.0.0.1:11311}"
export ROS_IP="${ROS_IP:-127.0.0.1}"
if [ -f /opt/ros/noetic/setup.bash ]; then
  set +u
  source /opt/ros/noetic/setup.bash >/dev/null 2>&1 || true
  set -u
fi
EOF
chmod 644 work/root/etc/profile.d/letools.sh

echo "2. Extracting vendor kuavo_humanoid_sdk and kuavo_msgs from cached workspace..."
mkdir -p work/vendor_tmp
tar -C work/vendor_tmp -xzf "$workspace" \
  official_workspace/src/kuavo_humanoid_sdk/kuavo_humanoid_sdk \
  official_workspace/devel/lib/python3/dist-packages/kuavo_msgs \
  official_workspace/devel/lib/python3/dist-packages/ocs2_msgs \
  official_workspace/devel/lib/python3/dist-packages/leju_mobile_base_msgs
cp -a work/vendor_tmp/official_workspace/src/kuavo_humanoid_sdk/kuavo_humanoid_sdk work/root/root/letools-learning/vendor/
cp -a work/vendor_tmp/official_workspace/devel/lib/python3/dist-packages/kuavo_msgs work/root/root/letools-learning/vendor/
cp -a work/vendor_tmp/official_workspace/devel/lib/python3/dist-packages/ocs2_msgs work/root/root/letools-learning/vendor/
cp -a work/vendor_tmp/official_workspace/devel/lib/python3/dist-packages/leju_mobile_base_msgs work/root/root/letools-learning/vendor/
rm -rf work/vendor_tmp

echo "3. Copying LeTools-Learning code and 80k model..."
app=work/root/root/letools-learning
mkdir -p "$app/configs/deploy" "$app/third_party/lerobot" "$app/outputs/train/dual_act_80k_n20/pretrained_model"
cp -a "$repo/kuavo_deploy" "$app/"
cp -a "$repo/kuavo_data" "$app/"
cp -a "$repo/lerobot_patches" "$app/"
cp -a "$repo/third_party/lerobot/src" "$app/third_party/lerobot/"
cp -a "$repo/configs/deploy/total" "$app/configs/deploy/"
cp -a "$repo/configs/platform" "$app/configs/"
find "$app" -name '__pycache__' -type d -exec rm -rf {} + 2>/dev/null || true

cp -a "$weights"/. "$app/outputs/train/dual_act_80k_n20/pretrained_model/"
sha256sum "$app/outputs/train/dual_act_80k_n20/pretrained_model/model.safetensors"

python3 - "$team_repo" <<'PY'
import json
import shutil
import sys
from pathlib import Path

app = Path("work/root/root/letools-learning")

# 3a. Update staged model config.json ONLY (weights untouched)
cfg_path = app / "outputs/train/dual_act_80k_n20/pretrained_model/config.json"
cfg = json.loads(cfg_path.read_text(encoding="utf-8"))
cfg["type"] = "act"
cfg["n_action_steps"] = 20
cfg["temporal_ensemble_coeff"] = None
cfg["pretrained_backbone_weights"] = None
cfg_path.write_text(json.dumps(cfg, indent=4) + "\n", encoding="utf-8")

# 3b–3c. Deploy the tracked config and policy boundary as staged copies.
shutil.copyfile(Path(sys.argv[1]) / "configs/task1/v2/deploy.yaml", app / "configs/deploy/deploy.yaml")
shutil.copyfile(
    Path(sys.argv[1]) / "policies/task1/v2/task1_dual_act_boundary.py",
    app / "kuavo_deploy/utils/task1_dual_act_boundary.py",
)

# 3d. Patch staged kuavo_deploy/eval.py so choice "3" triggers auto_test (matching check_submission.py)
eval_path = app / "kuavo_deploy/eval.py"
eval_txt = eval_path.read_text(encoding="utf-8")
old_branch = '''        elif sub_choice == "3":
            print("\\n是否录制 rosbag？\\n1 - 不录制\\n2 - 录制")
            record_choice = input("请选择 (1-2): ").strip()
            if record_choice not in ("1", "2"):
                print("❌ 无效选择: ", record_choice)
                continue
            start_task(["python3", str(script), "--task", "dagger", "--config", config_path],
                       record_run=record_choice == "2", task="dagger")
        elif sub_choice == "4":
            start_task(["python3", str(auto_test), "--task", "auto_test", "--config", config_path])'''
new_branch = '''        elif sub_choice == "3":
            start_task(["python3", str(auto_test), "--task", "auto_test", "--config", config_path])
        elif sub_choice == "4":
            print("\\n是否录制 rosbag？\\n1 - 不录制\\n2 - 录制")
            record_choice = input("请选择 (1-2): ").strip()
            if record_choice not in ("1", "2"):
                print("❌ 无效选择: ", record_choice)
                continue
            start_task(["python3", str(script), "--task", "dagger", "--config", config_path],
                       record_run=record_choice == "2", task="dagger")'''
assert old_branch in eval_txt, "eval.py branch pattern not found"
eval_path.write_text(eval_txt.replace(old_branch, new_branch, 1), encoding="utf-8")

# 3e. Patch staged kuavo_deploy/src/eval/sim_auto_test.py to enforce Task 1 dual ACT boundary + warmup
sim_path = app / "kuavo_deploy/src/eval/sim_auto_test.py"
sim_txt = sim_path.read_text(encoding="utf-8")
old_hook = '''    policy, preprocessor, postprocessor, pretrained_model_dir = setup_policy(
        pretrained_path, policy_type, device, task_prompt=task_prompt, inference_config=cfg
    )'''
new_hook = '''    policy, preprocessor, postprocessor, pretrained_model_dir = setup_policy(
        pretrained_path, policy_type, device, task_prompt=task_prompt, inference_config=cfg
    )
    if policy.config.type == "act" and set(policy.config.input_features) == {
        "observation.images.head_cam_h",
        "observation.images.wrist_cam_r",
        "observation.state",
    }:
        from kuavo_deploy.utils.task1_dual_act_boundary import (
            adapt_processors,
            register_task1_sim,
            warmup_policy,
        )
        config.env.env_name = register_task1_sim()
        preprocessor, postprocessor = adapt_processors(policy.config, preprocessor, postprocessor)
        warmup_policy(policy, preprocessor)'''
assert old_hook in sim_txt, "sim_auto_test.py hook pattern not found"
sim_path.write_text(sim_txt.replace(old_hook, new_hook, 1), encoding="utf-8")
# 3f. Reproduce the Python 3.12 findCaller fix from the submitted image.
roslogging = Path("work/root/opt/ros/noetic/lib/python3/dist-packages/rosgraph/roslogging.py")
ros_source = roslogging.read_text(encoding="utf-8")
frame_walk = """            if f.f_back:
                f = f.f_back

        # Jump up two more frames"""
finite_walk = """            if f.f_back:
                f = f.f_back
            else:
                f = None
                break

        if f is None or not hasattr(f, "f_code"):
            if sys.version_info > (3, 2):
                return file_name, lineno, func_name, None
            return file_name, lineno, func_name

        # Jump up two more frames"""
if finite_walk not in ros_source:
    if ros_source.count(frame_walk) != 1:
        raise RuntimeError("Unexpected ROS Noetic findCaller implementation; verify OPENLET_ROS_IMAGE")
    roslogging.write_text(ros_source.replace(frame_walk, finite_walk, 1), encoding="utf-8")
print("Staged app layer successfully!")
PY
du -sh work/root work/root/opt/ros/noetic work/root/root/letools-learning
