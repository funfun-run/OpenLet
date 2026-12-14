"""Limit temporary disk growth while running the official submission checker."""

import argparse
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import time


BASELINE = Path("work/storage_start.json")
LIMIT_BYTES = 19_000_000_000


def free(path: Path) -> int:
    """Return available bytes on the filesystem containing path."""
    status = os.statvfs(path)
    return status.f_bavail * status.f_frsize


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--snapshot", action="store_true", help="Record build filesystem capacity")
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    build_path = Path.cwd()
    host_volume = os.environ.get("OPENLET_HOST_VOLUME")
    if args.snapshot:
        BASELINE.parent.mkdir(parents=True, exist_ok=True)
        BASELINE.write_text(json.dumps({"build_free": free(build_path)}) + "\n", encoding="utf-8")
        return 0
    if not args.command:
        parser.error("provide a command to run, or use --snapshot")
    baseline = json.loads(BASELINE.read_text(encoding="utf-8"))["build_free"]
    persistent = int(os.environ.get("OPENLET_FINAL_ZIP_BYTES", "0"))
    host_path = Path(host_volume) if host_volume else None
    host_baseline = free(host_path) if host_path else 0
    process = subprocess.Popen(args.command, start_new_session=True)
    try:
        with Path("storage_monitor.log").open("a", buffering=1, encoding="utf-8") as log:
            while process.poll() is None:
                build_delta = baseline - free(build_path)
                host_delta = host_baseline - free(host_path) if host_path else 0
                print(f"{time.time():.3f} build_delta={build_delta} host_delta={host_delta}", file=log)
                if max(build_delta - persistent, host_delta) >= LIMIT_BYTES:
                    print("Stopping at 19 GB to retain headroom below the 20 GB limit", file=log)
                    os.killpg(process.pid, signal.SIGINT)
                    try:
                        process.wait(timeout=15)
                    except subprocess.TimeoutExpired:
                        os.killpg(process.pid, signal.SIGTERM)
                        process.wait(timeout=15)
                    return 75
                time.sleep(1)
    finally:
        if process.poll() is None:
            os.killpg(process.pid, signal.SIGINT)
    return process.returncode


if __name__ == "__main__":
    sys.exit(main())
