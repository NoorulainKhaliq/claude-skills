#!/usr/bin/env bash
# Links this repo into ~/.claude so edits here take effect immediately.
#
#   bash install.sh           show what would change (dry run)
#   bash install.sh --apply   make the changes
#
# Safe to re-run. Anything it would replace is moved to ~/.claude/backup-<timestamp>/ first.

set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
dest="$HOME/.claude"
apply=false
[ "${1:-}" = "--apply" ] && apply=true
backup="$dest/backup-$(date +%Y%m%d-%H%M%S)"

run() { if $apply; then "$@"; else echo "  would run: $*"; fi; }

link() { # link <source in repo> <target in ~/.claude>
  local src="$repo/$1" target="$dest/$2"
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$src" ]; then
    echo "ok       $2"
    return
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    echo "replace  $2 (old one goes to $backup/)"
    run mkdir -p "$(dirname "$backup/$2")"
    run mv "$target" "$backup/$2"
  else
    echo "add      $2"
  fi
  run mkdir -p "$(dirname "$target")"
  run ln -s "$src" "$target"
}

command -v jq >/dev/null || { echo "jq is required by the hooks: brew install jq" >&2; exit 1; }

for d in "$repo"/skills/*/; do link "skills/$(basename "$d")" "skills/$(basename "$d")"; done
for f in "$repo"/agents/*.md; do link "agents/$(basename "$f")" "agents/$(basename "$f")"; done
for f in "$repo"/hooks/*.sh; do link "hooks/$(basename "$f")" "hooks/$(basename "$f")"; done
link CLAUDE.md CLAUDE.md
link HUNT-LIST.md HUNT-LIST.md

# LESSONS.md is personal: copied once from the template, never linked, so it stays out of the repo.
if [ -e "$dest/LESSONS.md" ] && [ ! -L "$dest/LESSONS.md" ]; then
  echo "ok       LESSONS.md (private, left as is)"
else
  echo "add      LESSONS.md (private copy of LESSONS.template.md)"
  [ -L "$dest/LESSONS.md" ] && run mkdir -p "$backup" && run mv "$dest/LESSONS.md" "$backup/LESSONS.md"
  run cp "$repo/LESSONS.template.md" "$dest/LESSONS.md"
fi

# settings.json is copied, not linked: Claude Code rewrites it (e.g. "don't ask again").
if [ -f "$dest/settings.json" ] && cmp -s "$repo/settings.reference.json" "$dest/settings.json"; then
  echo "ok       settings.json"
else
  echo "replace  settings.json (old one goes to $backup/)"
  [ -f "$dest/settings.json" ] && run mkdir -p "$backup" && run cp "$dest/settings.json" "$backup/settings.json"
  run cp "$repo/settings.reference.json" "$dest/settings.json"
fi

if $apply; then
  echo "Done. Start a new Claude Code session to pick up the changes."
else
  echo
  echo "Dry run: nothing changed. Run 'bash install.sh --apply' to install."
fi
