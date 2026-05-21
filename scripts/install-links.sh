#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/skills"
SKILLS_DST="$HOME/.agents/skills"

mkdir -p "$SKILLS_DST"

for skill_path in "$SKILLS_SRC"/*; do
  [ -d "$skill_path" ] || continue
  skill_name="$(basename "$skill_path")"
  target="$SKILLS_DST/$skill_name"
  ln -sfn "$skill_path" "$target"
  echo "linked skill: $skill_name -> $target"
done

echo "done"
