#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p work
python3 bounded.py --snapshot

if [ ! -f work/sim_focal_base.tar.repaired ]; then
  if [ ! -f work/sim_focal_base.tar ]; then
    echo "Building sim_focal_base.tar..."
    bash make_base.sh
  fi
  python3 - <<'PY'
import copy, gzip, hashlib, io, json, tarfile
from pathlib import Path

aliases = dict(bin='usr/bin', sbin='usr/sbin', lib='usr/lib', lib64='usr/lib64')
def canonical(path):
    first, slash, rest = path.partition('/')
    return aliases.get(first, first) + slash + rest if slash else path

def repair(raw):
    members = {}
    with tarfile.open(fileobj=io.BytesIO(raw), mode='r:gz') as base:
        for member in base:
            member = copy.copy(member)
            member.name = canonical(member.name)
            if member.islnk():
                member.linkname = canonical(member.linkname)
            data = base.extractfile(member).read() if member.isreg() else None
            members[member.name] = member, data
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode='w') as archive:
        for name, (member, data) in sorted(
                members.items(), key=lambda item: (not item[1][0].isdir(),
                  item[1][0].islnk(), item[0].count('/'), item[0])):
            archive.addfile(member, io.BytesIO(data) if data is not None else None)
    raw = buf.getvalue()
    return gzip.compress(raw, compresslevel=5, mtime=0), hashlib.sha256(raw).hexdigest()

p = Path("work/sim_focal_base.tar")
with tarfile.open(p, "r") as src:
    cfg = json.load(src.extractfile("config.json"))
    manifest, = json.load(src.extractfile("manifest.json"))
    raw = src.extractfile(manifest["Layers"][0]).read()
fixed, diff = repair(raw)
manifest["Layers"][0] = f"{diff}/layer.tar"
cfg["rootfs"]["diff_ids"][0] = "sha256:" + diff
with tarfile.open("work/sim_focal_base.tar.fixed", "w") as out:
    for name, doc in [("config.json", cfg), ("manifest.json", manifest)]:
        b = json.dumps(doc).encode()
        m = tarfile.TarInfo(name)
        m.size = len(b)
        out.addfile(m, io.BytesIO(b))
    m = tarfile.TarInfo(manifest["Layers"][0])
    m.size = len(fixed)
    out.addfile(m, io.BytesIO(fixed))
Path("work/sim_focal_base.tar.fixed").replace(p)
Path("work/sim_focal_base.tar.repaired").write_text(diff + "\n")
print("Repaired sim_focal_base.tar:", p.stat().st_size, "diff:", diff)
PY
fi

if [ ! -f work/env.tar.gz ]; then
  echo "Compressing conda environment..."
  bash compress_runtime.sh
fi
ls -lh work/sim_focal_base.tar work/env.tar.gz work/env.diffid
