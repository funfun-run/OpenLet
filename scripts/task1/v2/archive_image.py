"""Stream a Docker-save tar into the sole image member of a submission ZIP."""
import argparse
import copy
import hashlib
import io
import json
from pathlib import Path
import tarfile
import zipfile


def json_data(value):
    return json.dumps(value, ensure_ascii=True, separators=(",", ":")).encode()


def add_bytes(archive, name, data):
    member = tarfile.TarInfo(name)
    member.size = len(data)
    archive.addfile(member, io.BytesIO(data))


def build_docker_tar(output, base_file, metadata):
    with tarfile.open(base_file) as base:
        manifest_raw = json.load(base.extractfile("manifest.json"))
        manifest = manifest_raw[0] if isinstance(manifest_raw, list) else manifest_raw
        config = json.load(base.extractfile(manifest["Config"]))
        configuration = copy.deepcopy(config["config"])
        path = "/root/letools-learning"
        configuration.update(
            WorkingDir=path, Entrypoint=None, Cmd=["bash"], User="",
            Env=[
                f"PATH={path}/myenv/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
                "LANG=C.UTF-8", "LC_ALL=C.UTF-8", "ROS_DISTRO=noetic",
                "ROS_MASTER_URI=http://127.0.0.1:11311", "ROS_IP=127.0.0.1",
                "BASH_ENV=/etc/profile.d/letools.sh", "HF_HUB_OFFLINE=1",
                "HF_DATASETS_OFFLINE=1", "PYTHONNOUSERSITE=1",
                "PYTHONDONTWRITEBYTECODE=1",
            ],
            Labels={"org.opencontainers.image.title": "OpenLET Task 1 Dual ACT 80000 n20",
                    "org.opencontainers.image.revision": "8647bc5"},
        )
        config["config"] = configuration
        config.pop("container_config", None)
        config.pop("container", None)
        config["history"] = config.get("history", []) + [
            {"created_by": "Pack validated local Python and CUDA runtime"},
            {"created_by": "Add Task 1 deployment, ROS dependencies, and frozen ACT weights"},
        ]
        extras = []
        for stem in ("env", "app"):
            layer = Path("work", f"{stem}.tar.gz")
            diff_id = Path("work", f"{stem}.diffid").read_text().split()[0]
            if len(diff_id) != 64:
                raise ValueError(f"Invalid diff ID for {stem}")
            config["rootfs"]["diff_ids"].append(f"sha256:{diff_id}")
            extras.append((f"{diff_id}/layer.tar", layer))
        configuration_data = json_data(config)
        config_path = hashlib.sha256(configuration_data).hexdigest() + ".json"
        layers = manifest["Layers"] + [name for name, file in extras]
        with tarfile.open(fileobj=output, mode="w|", bufsize=1024 * 1024) as result:
            add_bytes(result, config_path, configuration_data)
            add_bytes(result, "manifest.json", json_data([{
                "Config": config_path, "RepoTags": ["huofenghuang_task1:latest"], "Layers": layers,
            }]))
            for name in manifest["Layers"]:
                member = base.getmember(name)
                with base.extractfile(member) as source:
                    result.addfile(member, source)
            for name, file in extras:
                member = tarfile.TarInfo(name)
                member.size = file.stat().st_size
                with file.open("rb") as source:
                    result.addfile(member, source)
        metadata["image_id"] = "sha256:" + config_path[:-5]


class HashedTar:
    def __init__(self, output):
        self.output = output
        self.digest = hashlib.sha256()
        self.size = 0

    def write(self, data):
        self.digest.update(data)
        self.size += len(data)
        return self.output.write(data)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--base", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    metadata = {}
    with zipfile.ZipFile(args.output, "x", compression=zipfile.ZIP_STORED) as archive:
        with archive.open("火凤凰_task1.tar", "w", force_zip64=True) as member:
            stream = HashedTar(member)
            build_docker_tar(stream, args.base, metadata)
        archive.write("run_with_gpu.sh", "run_with_gpu.sh")
    metadata.update(tar_bytes=stream.size, tar_sha256=stream.digest.hexdigest())
    Path("image_identity.json").write_text(json.dumps(metadata, indent=2) + "\n")


if __name__ == "__main__":
    main()
