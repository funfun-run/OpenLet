#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p work
ros_image=${OPENLET_ROS_IMAGE:-kuavo_opensource_mpc_wbc_img:0.6.1-gpu}
docker run --rm --name huofenghuang_task1_base_build --network none --entrypoint /bin/bash \
    "$ros_image" -c '
set -euo pipefail
packages=(base-files base-passwd bash dash coreutils grep sed util-linux libc6 libgcc-s1 libstdc++6 libtinfo6 zlib1g libbz2-1.0 liblzma5 libzstd1 libssl1.1 libcrypt1 libffi7 libexpat1 libuuid1 libblkid1 libmount1 libpcre2-8-0 libacl1 libattr1 libselinux1 libcap2 libpam0g libaudit1 libgmp10 libgomp1 libasound2 libjack-jackd2-0 libusb-1.0-0 ca-certificates netbase passwd tzdata)
{
    for package in "${packages[@]}"; do
        dpkg-query -L "$package" 2>/dev/null || true
    done
    printf "%s\n" /bin /sbin /lib /lib64 /usr /usr/bin /usr/sbin /usr/lib /usr/lib64 /usr/lib/x86_64-linux-gnu /var /var/tmp /etc /etc/passwd /etc/group /etc/nsswitch.conf /etc/ld.so.conf /etc/ld.so.conf.d /etc/ld.so.conf.d/x86_64-linux-gnu.conf /etc/ld.so.conf.d/libc.conf /etc/ssl/certs/ca-certificates.crt /tmp /root /home /opt /dev /proc /sys /run
}
' > work/dpkg_paths.txt
docker run --rm -i --name huofenghuang_task1_base_stream --network none --entrypoint /bin/bash \
    "$ros_image" -c '
set -euo pipefail
while IFS= read -r f; do
  case "$f" in
    /|/.|/usr/share/doc*|/usr/share/man*|/usr/share/info*|/usr/share/locale*|/usr/share/zoneinfo/posix/*|/usr/share/zoneinfo/right/*) continue;;
  esac
  if [[ -e "$f" || -L "$f" ]]; then printf "%s\n" "${f#/}"; fi
done | LC_ALL=C sort -u | tar --numeric-owner --no-recursion -C / -cf - -T -
' < work/dpkg_paths.txt | tee >(sha256sum > work/base.diffid) | pigz -5 -p 2 > work/base.tar.gz
wait
python3 - <<'PY'
import io, json, tarfile
from pathlib import Path
blob=Path('work/base.tar.gz')
diff=Path('work/base.diffid').read_text().split()[0]
assert len(diff)==64
layer_path=diff+'/layer.tar'
config=dict(architecture='amd64', os='linux', config={},
            rootfs={'type':'layers','diff_ids':['sha256:'+diff]},
            history=[{'created_by':'Focal runtime packages from the verified OpenLET ROS image'}])
manifest=[{'Config':'config.json','Layers':[layer_path],'RepoTags':[]}]
with tarfile.open('work/sim_focal_base.tar','w') as archive:
    for name, doc in [('config.json',config),('manifest.json',manifest)]:
        data=json.dumps(doc).encode()
        member=tarfile.TarInfo(name)
        member.size=len(data)
        archive.addfile(member, io.BytesIO(data))
    archive.add(blob,arcname=layer_path)
PY
