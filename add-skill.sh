#!/usr/bin/env bash
# Copy skills from this library into another repo.
# Usage: ./add-skill.sh /path/to/repo skill-name [skill-name ...]
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
[ "$#" -ge 2 ] || { echo "Usage: $0 /path/to/repo skill-name..." >&2; echo "My skills:" >&2; ls "$here/ks-skills" >&2; echo "Matt Pocock's skills:" >&2; ls "$here/mp-skills" | grep -v LICENSE >&2; exit 1; }
repo="$1"; shift
[ -d "$repo" ] || { echo "No such folder: $repo" >&2; exit 1; }
for name in "$@"; do
  src="$here/ks-skills/$name"; dest="$repo/.claude/skills/$name"
  [ -d "$src" ] || src="$here/mp-skills/$name"
  [[ "$name" != */* && -f "$src/SKILL.md" ]] || { echo "Unknown skill: $name" >&2; exit 1; }
  if [ -e "$dest" ]; then echo "Skipped $name (already there)"; continue; fi
  mkdir -p "$repo/.claude/skills"
  cp -R "$src" "$dest"
  echo "Added $name"
done
