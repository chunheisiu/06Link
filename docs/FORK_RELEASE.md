# Fork release builds (GitHub Actions)

Use this when your fork tracks [my-bug/06Link](https://github.com/my-bug/06Link) on `main` without committing a fork-specific `signing_certificate_sha256` in `project.json`.

## You do not get a release keystore from upstream

`06link-mfi-assets` only has **CarPlay MFi** files (`identity.pk8`, `certificate.p7b`). The **APK release keystore** (`.p12` + password) is yours to create and back up. Upstream’s maintainer keystore is not published.

If you previously installed a release APK from this fork’s GitHub Releases and you no longer have that `.p12`, you must **uninstall** the old app before installing an APK signed with a new keystore.

### Create a new fork release keystore (one time)

On Linux (in the repo):

```sh
bash scripts/create_fork_release_keystore.sh
```

This writes `.private/06link-release.p12`, `.private/06link-release-password.txt`, and `project.local.json` with the matching certificate SHA-256. **Back up the `.p12` and password** somewhere safe (password manager, encrypted disk).

Manual equivalent: see [BUILD.md](BUILD.md) for paths under `.private/`.

### MFI files for GitHub Actions

From `06link-mfi-assets` you can paste the committed base64 files as secrets:

- `MFI_IDENTITY_PK8_B64` ← contents of `identity.pk8.b64` (single line)
- `MFI_CERTIFICATE_P7B_B64` ← contents of `certificate.p7b.b64`

Or base64 your own copies under `.private/runtime-assets/assets/offline-mfi/`.

## Local release

1. Place credentials under `.private/` as described in [BUILD.md](BUILD.md).
2. Copy the example and set your release certificate fingerprint (if you did not use `create_fork_release_keystore.sh`):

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
  - Push tag `v*` (e.g. `v1.2.69`): **preferred** — builds APKs and publishes a GitHub Release.
  - `workflow_dispatch` (Actions → Run workflow): same build, artifacts only (no new Release unless you also use a tag).

### Trigger from the command line (no `workflow_dispatch` permission needed)

Automation tokens (including many Cursor Cloud Agent git credentials) can **push** but often return **403** on `workflow_dispatch`. Use a version tag instead:

```sh
bash scripts/trigger_release_build.sh
```

### Manual UI

**Actions → Release build → Run workflow** uses your logged-in GitHub session and works even when API tokens cannot dispatch workflows.