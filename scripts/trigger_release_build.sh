#!/usr/bin/env bash
# Trigger the Release build workflow without workflow_dispatch (git push only).
# Cloud agent / PAT tokens often lack actions:write; tag push still works.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
git fetch origin main
git checkout main
git pull --ff-only origin main
VER=$(python3 -c "import json; print(json.load(open('project.json'))['version_name'])")
TAG="v${VER}"
if [[ "${1:-}" == "--dry-run" ]]; then
  echo "Would tag and push: $TAG at $(git rev-parse --short HEAD)"
  exit 0
fi
git tag -f "$TAG" main
git push -f origin "$TAG"
echo "Pushed $TAG — see Actions → Release build"
echo "https://github.com/chunheisiu/06Link/actions/workflows/release-build.yml"