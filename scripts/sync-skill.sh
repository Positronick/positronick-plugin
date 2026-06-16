#!/usr/bin/env sh
# Re-vendor the canonical positronick skill from the CLI repo — the single
# source of truth, CI-pinned to the Go contracts. Run after the CLI skill changes.
set -eu
dest="$(cd "$(dirname "$0")/.." && pwd)/plugins/positronick/skills/positronick/SKILL.md"
gh api "repos/Positronick/cli/contents/skills/positronick/SKILL.md?ref=main" -q '.content' \
  | base64 -d > "$dest"
echo "Synced $dest from Positronick/cli@main"
