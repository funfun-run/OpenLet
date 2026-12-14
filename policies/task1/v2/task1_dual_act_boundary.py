"""Observation, action, and camera-native boundary for Task 1 Dual-Camera 80k ACT (n20)."""
from copy import copy, deepcopy
import time

import gymnasium as gym
import numpy as np
import rospy
import torch

from kuavo_deploy.config import get_arm_joint_slice
from kuavo_deploy.kuavo_env.KuavoSimEnv import KuavoSimEnv
from kuavo_humanoid_sdk.msg.kuavo_msgs.msg import sensorsData

CAMERAS = ("observation.images.head_cam_h", "observation.images.wrist_cam_r")
STATE = "observation.state"
HAND = slice(7, 18)
SG100_SCALE = float(np.float32(1.57))


def adapt_processors(policy_config, preprocessor, postprocessor):
    if (
        policy_config.type != "act"
        or set(policy_config.input_features) != {*CAMERAS, STATE}
        or any(tuple(policy_config.input_features[c].shape) != (3, 480, 640) for c in CAMERAS)
        or tuple(policy_config.input_features[STATE].shape) != (18,)
        or tuple(policy_config.output_features["action"].shape) != (18,)
        or (policy_config.chunk_size, policy_config.n_action_steps, policy_config.temporal_ensemble_coeff)
        != (50, 20, None)
    ):
        raise ValueError("Unexpected policy contract for Task 1 Dual-Camera 80k ACT n20")

    def observation_to_policy(observation):
        images = {key: observation[key] for key in CAMERAS}
        for key, rgb in images.items():
            if rgb.shape != (1, 3, 480, 640) or rgb.dtype != torch.float32:
                raise ValueError(f"Expected native (1,3,480,640) float32 for {key}, got {rgb.shape} {rgb.dtype}")
            if not torch.isfinite(rgb).all():
                raise ValueError(f"Nonfinite pixels in {key}")
        state = observation[STATE]
        if state.shape != (1, 18) or not torch.isfinite(state).all():
            raise ValueError(f"Expected 18 finite states, got {state.shape}")
        state = state.clone()
        state[:, HAND] /= SG100_SCALE
        return preprocessor({**images, STATE: state})

    def policy_to_action(action):
        physical = postprocessor(action).clone()
        if physical.shape != (1, 18) or not torch.isfinite(physical).all():
            raise ValueError("Expected 18 finite Task 1 action targets")
        physical[:, HAND] *= SG100_SCALE
        return physical

    return observation_to_policy, policy_to_action


def warmup_policy(policy, observation_to_policy, steps=3):
    torch.backends.cudnn.benchmark = True
    dummy_obs = {
        CAMERAS[0]: torch.zeros((1, 3, 480, 640), dtype=torch.float32),
        CAMERAS[1]: torch.zeros((1, 3, 480, 640), dtype=torch.float32),
        STATE: torch.zeros((1, 18), dtype=torch.float32),
    }
    with torch.inference_mode():
        processed = observation_to_policy(dummy_obs)
        for _ in range(steps):
            out = policy.predict_action_chunk(processed)
            if not torch.isfinite(out).all():
                raise RuntimeError("Warmup produced non-finite actions")
        torch.cuda.synchronize()
    policy.reset()


def register_task1_sim():
    class Task1DualCamSimulator(KuavoSimEnv):
        def _set_config(self, env_config):
            native = copy(env_config)
            native.obs_key_map = deepcopy(env_config.obs_key_map)
            for camera in CAMERAS:
                key = camera.rsplit(".", 1)[-1]
                entry = native.obs_key_map[key]
                entry["handle"]["params"].pop("resize_wh", None)
            super()._set_config(native)

        def _set_observation_space(self):
            live_map = self.obs_key_map
            declaration = deepcopy(live_map)
            for camera in CAMERAS:
                key = camera.rsplit(".", 1)[-1]
                declaration[key]["handle"]["params"]["resize_wh"] = (480, 640)
            try:
                self.obs_key_map = declaration
                super()._set_observation_space()
            finally:
                self.obs_key_map = live_map
            for camera in CAMERAS:
                self.observation_space.spaces[camera] = gym.spaces.Box(
                    low=0.0, high=1.0, shape=(1, 3, 480, 640), dtype=np.float32
                )

        def reset(self, **kwargs):
            observation, info = super().reset(**kwargs)
            deadline = time.monotonic() + 4.0
            while time.monotonic() < deadline:
                try:
                    msg = rospy.wait_for_message(
                        "/sensors_data_raw", sensorsData, timeout=max(0.05, deadline - time.monotonic())
                    )
                except rospy.ROSException:
                    break
                q = list(msg.joint_data.joint_q)
                if len(q) >= 2 and np.isfinite(q[-1]) and q[-1] >= 0.34:
                    break
            time.sleep(0.5)
            return self.get_obs(), info

        def prepare_inactive_hold(self):
            if getattr(self, "_task1_left_arm_held", False):
                return
            message = rospy.wait_for_message("/sensors_data_raw", sensorsData, timeout=8)
            begin, end = get_arm_joint_slice("5w")
            arms = np.asarray(message.joint_data.joint_q[begin:end], dtype=np.float64)
            if arms.shape != (14,) or not np.isfinite(arms).all():
                raise ValueError("Expected 14 finite measured arm positions at reset")
            self.arm_init[:7] = arms[:7]
            self._task1_left_arm_held = True

    name = "OpenLET-Task1-DualACT80k-v0"
    if name not in gym.registry:
        gym.register(name, entry_point=Task1DualCamSimulator)
    return name
