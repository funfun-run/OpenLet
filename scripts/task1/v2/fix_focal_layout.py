"""Preserve Focal usrmerge links while building a portable layer tar."""
import copy
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import tarfile
import zipfile

from archive_image import HashedTar, add_bytes, json_data

package = Path('火凤凰_task1.zip')
replacement = Path('火凤凰_task1.zip.rebuild')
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
    base = io.BytesIO()
    with tarfile.open(fileobj=base, mode='w') as archive:
        for name, (member, data) in sorted(
                members.items(), key=lambda item: (not item[1][0].isdir(),
                  item[1][0].islnk(), item[0].count('/'), item[0])):
            archive.addfile(member, io.BytesIO(data) if data is not None else None)
    raw = base.getvalue()
    return gzip.compress(raw, compresslevel=5, mtime=0), hashlib.sha256(raw).hexdigest()


with zipfile.ZipFile(package) as original, original.open('火凤凰_task1.tar') as stream, tarfile.open(fileobj=stream, mode='r|') as source:
    config_member = source.next()
    cfg = json.load(source.extractfile(config_member))
    manifest_member = source.next()
    manifest, = json.load(source.extractfile(manifest_member))
    old_base = source.next()
    assert old_base.name == manifest['Layers'][0]
    raw = source.extractfile(old_base).read()
    fixed, diff = repair(raw)
    manifest['Layers'][0] = f'{diff}/layer.tar'
    cfg['rootfs']['diff_ids'][0] = 'sha256:' + diff
    cfg['history'][0]['created_by'] += '; normalize usrmerge paths'
    data = json_data(cfg)
    image_id = hashlib.sha256(data).hexdigest()
    manifest['Config'] = image_id + '.json'
    # Load this small OS-only archive separately before using the full ZIP.
    with tarfile.open('focal_base_probe.tar', 'w') as probe:
        base_config = dict(architecture='amd64', os='linux', config={'Cmd':['/bin/bash']},
                           rootfs={'type':'layers','diff_ids':['sha256:'+diff]})
        add_bytes(probe, 'config.json', json_data(base_config))
        add_bytes(probe, 'manifest.json', json_data([{'Config':'config.json','RepoTags':['huofenghuang_task1_focal_probe:latest'],'Layers':[manifest['Layers'][0]]}]))
        add_bytes(probe, manifest['Layers'][0], fixed)
    with zipfile.ZipFile(replacement, 'x', compression=zipfile.ZIP_STORED) as zip_out:
        with zip_out.open('火凤凰_task1.tar', 'w', force_zip64=True) as zip_member:
            hashed = HashedTar(zip_member)
            with tarfile.open(fileobj=hashed, mode='w|', bufsize=1024*1024) as tar_out:
                add_bytes(tar_out, manifest['Config'], data)
                add_bytes(tar_out, 'manifest.json', json_data([manifest]))
                add_bytes(tar_out, manifest['Layers'][0], fixed)
                while True:
                    member = source.next()
                    if member is None:
                        break
                    with source.extractfile(member) as file:
                        tar_out.addfile(member, file)
        zip_out.writestr('run_with_gpu.sh', original.read('run_with_gpu.sh'))
    result = {'image_id':'sha256:'+image_id, 'tar_bytes':hashed.size,
              'tar_sha256':hashed.digest.hexdigest()}
os.replace(replacement, package)
Path('image_identity.json').write_text(json.dumps(result, indent=2)+'\n')
print(result, flush=True)
