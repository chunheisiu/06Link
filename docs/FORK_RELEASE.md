# Fork release builds (GitHub Actions)

Use this when your fork tracks [my-bug/06Link](https://github.com/my-bug/06Link) on `main` without committing a fork-specific `signing_certificate_sha256` in `project.json`.

## Local release

1. Place credentials under `.private/` as described in [BUILD.md](BUILD.md).
2. Copy the example and set your release certificate fingerprint:

```sh
cp project.local.json.example project.local.json
```

`project.local.json` is gitignored. Only signing-related keys are allowed.

Alternatively set `SIXLINK_SIGNING_CERT_SHA256` for a one-off build.

## GitHub Actions secrets

In the fork repo: **Settings → Secrets and variables → Actions → New repository secret**

| Secret | Value |
| --- | --- |
| `SIXLINK_RELEASE_P12_B64` | Base64 of `.private/06link-release.p12` |
| `SIXLINK_RELEASE_PASSWORD` | Keystore password |
| `MFI_IDENTITY_PK8_B64` | Base64 of `identity.pk8` |
| `MFI_CERTIFICATE_P7B_B64` | Base64 of `certificate.p7b` |
| `SIXLINK_SIGNING_CERT_SHA256` | Optional; if omitted, computed from the keystore during the workflow |

Generate base64 (local):

```sh
base64 -w0 .private/06link-release.p12
```

## Workflows

- **Source build** (existing): debug only, no secrets.
- **Release build** (`.github/workflows/release-build.yml`):
  - `workflow_dispatch`: builds release + debug APKs and uploads workflow artifacts.
  - Push tag `v*` (e.g. `v1.2.69`): same build, plus attaches APKs to a GitHub Release.

After syncing upstream on `main`, tag the release with the version from `project.json`:

```sh
git tag v1.2.69
git push origin v1.2.69
```