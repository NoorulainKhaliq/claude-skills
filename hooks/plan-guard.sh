#!/usr/bin/env bash
# PreToolUse(Edit|Write|MultiEdit|NotebookEdit): in repos that opt in, no edits
# until the plan is approved.
#
# A repo opts in with a .plan-guard file at its root. In an opted-in repo, edits
# are blocked until .plan-approved exists at the root (created by /plan after I
# approve). Every other repo, and every file outside a git repo, is never blocked:
# small edits and config repos shouldn't need a plan.
#
# Always allowed, even in an opted-in repo: PLAN.md, LESSONS.md, .plan-approved.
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
[ -e "$root/.plan-guard" ] || exit 0
[ -e "$root/.plan-approved" ] && exit 0

echo "Blocked: $root requires an approved plan (it has a .plan-guard file). Run /plan first and wait for approval; it creates .plan-approved." >&2
exit 2
