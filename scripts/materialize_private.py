#!/usr/bin/env python3
"""Materialize .private/ release inputs from base64 environment variables (CI secrets)."""
from __future__ import annotations

import base64
import json
import os
import re
import subprocess
import sys
from pathlib import Path


REQUIRED = (
    'SIXLINK_RELEASE_P12_B64',
    'SIXLINK_RELEASE_PASSWORD',
    'MFI_IDENTITY_PK8_B64',
    'MFI_CERTIFICATE_P7B_B64',
)


def write_b64(path: Path, value: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(base64.standard_b64decode(value))
    path.chmod(0o600)


def certificate_sha256(keystore: Path, password: str, alias: str) -> str:
    probe = subprocess.run(
        ['keytool', '-list', '-v', '-keystore', str(keystore), '-storepass', password, '-alias', alias],
        check=True, capture_output=True, text=True)
    for line in probe.stdout.splitlines():
        if line.strip().startswith('SHA256:'):
            return line.split(':', 1)[1].strip().replace(':', '').lower()
    raise ValueError('Could not read signing certificate SHA-256 from keystore')


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    missing = [name for name in REQUIRED if not os.environ.get(name)]
    if missing:
        sys.exit('Missing required environment variables: ' + ', '.join(missing))

    priv = root / '.private'
    write_b64(priv / '06link-release.p12', os.environ['SIXLINK_RELEASE_P12_B64'])
    password = os.environ['SIXLINK_RELEASE_PASSWORD']
    password_path = priv / '06link-release-password.txt'
    password_path.write_text(password.rstrip('\n') + '\n', encoding='utf-8')
    password_path.chmod(0o600)

    mfi = priv / 'runtime-assets/assets/offline-mfi'
    write_b64(mfi / 'identity.pk8', os.environ['MFI_IDENTITY_PK8_B64'])
    write_b64(mfi / 'certificate.p7b', os.environ['MFI_CERTIFICATE_P7B_B64'])

    config = json.loads((root / 'project.json').read_text(encoding='utf-8'))
    alias = config.get('signing_alias', '06link-release')
    cert_sha = os.environ.get('SIXLINK_SIGNING_CERT_SHA256', '').strip().lower()
    if cert_sha:
        if not re.fullmatch(r'[0-9a-f]{64}', cert_sha):
            raise ValueError('SIXLINK_SIGNING_CERT_SHA256 must be 64 lowercase hex digits')
    else:
        cert_sha = certificate_sha256(priv / '06link-release.p12', password, alias)

    local = root / 'project.local.json'
    local.write_text(json.dumps({'signing_certificate_sha256': cert_sha}, indent=2) + '\n', encoding='utf-8')
    local.chmod(0o600)
    print('Wrote', local.relative_to(root), 'and .private/ release assets')


if __name__ == '__main__':
    main()