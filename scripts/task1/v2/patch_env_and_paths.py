"""Append a minimal Python/ROS environment and symlink fix layer to the Task 1 submission ZIP."""
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import tarfile
import zipfile

from archive_image import HashedTar, add_bytes, json_data


PYTHONPATH_VALUE = (
    "/root/letools-learning:"
    "/root/letools-learning/vendor:"
    "/root/letools-learning/third_party/lerobot/src:"
    "/opt/ros/noetic/lib/python3/dist-packages"
)
LD_LIBRARY_PATH_VALUE = "/opt/ros/noetic/lib:/usr/lib/x86_64-linux-gnu"


def add_regular_file(archive, arcname, text, mode=0o644):
    data = text.encode("utf-8")
    info = tarfile.TarInfo(arcname)
    info.size = len(data)
    info.mode = mode
    info.uid = 0
    info.gid = 0
    info.uname = ""
    info.gname = ""
    archive.addfile(info, io.BytesIO(data))


def add_symlink(archive, arcname, target):
    info = tarfile.TarInfo(arcname)
    info.type = tarfile.SYMTYPE
    info.linkname = target
    info.mode = 0o777
    info.uid = 0
    info.gid = 0
    info.uname = ""
    info.gname = ""
    archive.addfile(info)


def build_compat_layer():
    pth_content = "\n".join(PYTHONPATH_VALUE.split(":")) + "\n"
    shell_hook = (
        "if [ -f /etc/profile.d/letools.sh ]; then\n"
        "  . /etc/profile.d/letools.sh\n"
        "fi\n"
    )
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w", format=tarfile.PAX_FORMAT) as layer:
        add_regular_file(
            layer,
            "root/letools-learning/myenv/lib/python3.12/site-packages/letools_ros.pth",
            pth_content,
            mode=0o644,
        )
        add_regular_file(layer, "root/.bashrc", shell_hook, mode=0o644)
        add_regular_file(layer, "root/.profile", shell_hook, mode=0o644)
        add_regular_file(layer, "etc/bash.bashrc", shell_hook, mode=0o644)
        add_symlink(layer, "usr/bin/python3", "/root/letools-learning/myenv/bin/python")
        add_symlink(layer, "usr/bin/python", "/root/letools-learning/myenv/bin/python")
    raw = buf.getvalue()
    diff_id = hashlib.sha256(raw).hexdigest()
    compressed = gzip.compress(raw, compresslevel=5, mtime=0)
    return diff_id, f"{diff_id}/layer.tar", compressed


def update_env(env_list):
    updates = {
        "PYTHONPATH": PYTHONPATH_VALUE,
        "LD_LIBRARY_PATH": LD_LIBRARY_PATH_VALUE,
    }
    kept = []
    seen = set()
    for entry in env_list or []:
        key, _, _ = entry.partition("=")
        if key in updates:
            if key not in seen:
                kept.append(f"{key}={updates[key]}")
                seen.add(key)
        else:
            kept.append(entry)
    for key, val in updates.items():
        if key not in seen:
            kept.append(f"{key}={val}")
    return kept


def main():
    package = Path("火凤凰_task1.zip")
    replacement = Path("火凤凰_task1.zip.rebuild")
    if replacement.exists():
        replacement.unlink()

    diff_id, layer_name, compressed_layer = build_compat_layer()
    print(f"Built compat layer {layer_name} ({len(compressed_layer)} bytes compressed)", flush=True)

    with zipfile.ZipFile(package, "r") as original, original.open("火凤凰_task1.tar") as stream, tarfile.open(
        fileobj=stream, mode="r|"
    ) as source:
        first = source.next()
        assert first is not None
        cfg = json.load(source.extractfile(first))
        second = source.next()
        assert second is not None and second.name == "manifest.json", f"Unexpected second tar member: {second.name}"
        manifest_raw = json.load(source.extractfile(second))
        manifest = manifest_raw[0] if isinstance(manifest_raw, list) else manifest_raw

        cfg["config"]["Env"] = update_env(cfg["config"].get("Env"))
        cfg["rootfs"]["diff_ids"].append(f"sha256:{diff_id}")
        cfg["history"] = cfg.get("history", []) + [
            {"created_by": "Fix interactive shell Env, letools_ros.pth, and /usr/bin/python3 symlinks"}
        ]
        manifest["Layers"].append(layer_name)

        cfg_bytes = json_data(cfg)
        image_id = hashlib.sha256(cfg_bytes).hexdigest()
        manifest["Config"] = f"{image_id}.json"

        with zipfile.ZipFile(replacement, "x", compression=zipfile.ZIP_STORED) as zip_out:
            with zip_out.open("火凤凰_task1.tar", "w", force_zip64=True) as zip_member:
                hashed = HashedTar(zip_member)
                with tarfile.open(fileobj=hashed, mode="w|", bufsize=1024 * 1024) as tar_out:
                    add_bytes(tar_out, manifest["Config"], cfg_bytes)
                    add_bytes(tar_out, "manifest.json", json_data([manifest]))
                    while True:
                        member = source.next()
                        if member is None:
                            break
                        with source.extractfile(member) as fobj:
                            tar_out.addfile(member, fobj)
                    add_bytes(tar_out, layer_name, compressed_layer)
            zip_out.writestr("run_with_gpu.sh", original.read("run_with_gpu.sh"))

    zip_bytes = replacement.stat().st_size
    assert zip_bytes < 5_000_000_000, f"ZIP too large: {zip_bytes}"
    os.replace(replacement, package)

    h = hashlib.sha256()
    with package.open("rb") as f:
        for chunk in iter(lambda: f.read(8 * 1024 * 1024), b""):
            h.update(chunk)
    zip_sha = h.hexdigest()

    identity = {
        "image_id": f"sha256:{image_id}",
        "tar_bytes": hashed.size,
        "tar_sha256": hashed.digest.hexdigest(),
    }
    Path("image_identity.json").write_text(json.dumps(identity, indent=2) + "\n", encoding="utf-8")
    Path("zip.sha256").write_text(f"{zip_sha}  {package.name}\n", encoding="utf-8")
    print(f"ZIP_BYTES={zip_bytes}")
    print(f"ZIP_SHA256={zip_sha}")
    print(json.dumps(identity, indent=2))


if __name__ == "__main__":
    main()
