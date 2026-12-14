"""Verify the submitted v2 image without starting a simulated episode."""
import hashlib
from pathlib import Path

import cv2
import numpy as np
import torch
from sensor_msgs.msg import CompressedImage
from kuavo_humanoid_sdk.msg.kuavo_msgs.msg import sensorsData
from kuavo_deploy.config import load_kuavo_config
from kuavo_deploy.src.eval.sim_auto_test import setup_policy
from kuavo_deploy.utils.task1_dual_act_boundary import (
    CAMERAS,
    SG100_SCALE,
    adapt_processors,
    register_task1_sim,
    warmup_policy,
)

cfg = load_kuavo_config("configs/deploy/deploy.yaml", task="auto_test")
assert cfg.env.inference_env == "sim"
assert cfg.inference.eval_episodes == 100 and cfg.inference.max_episode_steps == 700
assert list(cfg.env.head_init) == [0.0, 0.349066]
cams = [k for k in cfg.env.obs_key_map if "cam" in k or "depth" in k]
assert set(cams) == {"head_cam_h", "wrist_cam_r"}, f"Unexpected cameras: {cams}"
assert not Path(cfg.inference.pretrained_path).is_absolute()

weight = Path(cfg.inference.pretrained_path) / "model.safetensors"
with weight.open("rb") as fp:
    assert hashlib.file_digest(fp, "sha256").hexdigest() == "9374e085adeab3be49009c88f971d33056662c0c07af18dc5f9e53443c4267d9"

assert torch.cuda.is_available()
print("CUDA", torch.__version__, torch.cuda.get_device_name(), flush=True)
assert register_task1_sim() == "OpenLET-Task1-DualACT80k-v0"

policy, pre, post, model_path = setup_policy(
    cfg.inference.pretrained_path, "act", torch.device("cuda"), inference_config=cfg.inference
)
assert (policy.config.chunk_size, policy.config.n_action_steps, policy.config.temporal_ensemble_coeff) == (50, 20, None)

to_policy, from_policy = adapt_processors(policy.config, pre, post)
warmup_policy(policy, to_policy, steps=3)

obs = {"observation.state": torch.linspace(0.0, 0.17, 18)[None]}
for idx, cam in enumerate(CAMERAS):
    bgr = np.zeros((480, 640, 3), dtype=np.uint8)
    bgr[..., idx] = 180
    ok, encoded = cv2.imencode(".jpg", bgr)
    assert ok
    msg = CompressedImage(format="jpeg", data=encoded.tobytes())
    rgb = cv2.cvtColor(cv2.imdecode(np.frombuffer(msg.data, dtype=np.uint8), cv2.IMREAD_COLOR), cv2.COLOR_BGR2RGB)
    obs[cam] = torch.from_numpy(rgb).permute(2, 0, 1)[None].float() / 255.0

prepared = to_policy(obs)
for cam in CAMERAS:
    assert prepared[cam].shape == (1, 3, 480, 640)
assert prepared["observation.state"].shape == (1, 18)

with torch.inference_mode():
    raw = policy.select_action(prepared)
    assert len(policy._action_queue) == 19
    physical = from_policy(raw)
    dataset_action = post(raw.clone())

torch.testing.assert_close(physical[:, :7], dataset_action[:, :7], rtol=0, atol=0)
torch.testing.assert_close(physical[:, 7:], dataset_action[:, 7:] * SG100_SCALE, rtol=0, atol=0)
torch.cuda.synchronize()
assert physical.shape == (1, 18) and torch.isfinite(physical).all()
print("ACT 80k dual 480x640 n20 check + CUDA forward + SG100 18D action: PASS", flush=True)
