#!/usr/bin/env bash
# PreToolUse(Edit|Write|MultiEdit|NotebookEdit): no code edits in a git repo until
# its plan is approved (.plan-approved at the repo root, created by /plan).
#
# Always allowed: files outside a git repo, PLAN.md, LESSONS.md, .plan-approved,
# and repos that opt out with a .no-plan-guard file at their root.
# Blocking = exit 2; the stderr message is shown to Claude.

set -euo pipefail

input="$(cat)"
file="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")"
[ -z "$file" ] && exit 0

case "$(basename "$file")" in
  PLAN.md | LESSONS.md | .plan-approved) exit 0 ;;
esac

dir="$(dirname "$file")"
while [ ! -d "$dir" ] && [ "$dir" != "/" ]; do dir="$(dirname "$dir")"; done

root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || true)"
[ -z "$root" ] && exit 0
[ -e "$root/.no-plan-guard" ] && exit 0
[ -e "$root/.plan-approved" ] && exit 0

echo "Blocked: no approved plan in $root. Run /plan first and wait for approval (it creates .plan-approved). For a repo that doesn't need plans, add a .no-plan-guard file at its root." >&2
exit 2
