#!/usr/bin/env bash
# Push this kit to GitHub. usage: ./push.sh <owner/repo>   (default: quarry)
set -euo pipefail
REPO="${1:-quarry}"
if ! GH_HOST=github.com GH_CONFIG_DIR="$HOME/.config/gh" /usr/bin/gh.real auth status >/dev/null 2>&1; then
  echo "not signed in to github.com; run:" >&2
  echo "  GH_HOST=github.com GH_CONFIG_DIR=\$HOME/.config/gh /usr/bin/gh.real auth login -h github.com -p https -w" >&2
  exit 1
fi
GH_HOST=github.com GH_CONFIG_DIR="$HOME/.config/gh" /usr/bin/gh.real repo create "$REPO" --public --source=. --remote=origin --push
