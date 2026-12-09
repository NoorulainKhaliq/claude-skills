#!/usr/bin/env bash
# PreToolUse(Bash): block git commands that destroy work or bypass review.
# Blocking = exit 2; the stderr message is shown to Claude.

set -euo pipefail

input="$(cat)"
cmd="$(jq -r '.tool_input.command // empty' <<<"$input")"
cwd="$(jq -r '.cwd // empty' <<<"$input")"
[ -z "$cmd" ] && exit 0

block() {
  echo "Blocked: $1" >&2
  exit 2
}

# A leading `+` on a refspec (git push origin +feat) force-pushes without a flag.
grep -qE 'git[^;&|]*push[^;&|]*(--force|-f( |$)|--force-with-lease| \+[^ ])' <<<"$cmd" && block "force-push rewrites shared history. Merge instead."
grep -qE 'git[^;&|]*reset[^;&|]*--hard' <<<"$cmd" && block "reset --hard throws away uncommitted work. Use git stash, or ask me."
grep -qE 'git[^;&|]*clean[^;&|]*-[a-zA-Z]*f' <<<"$cmd" && block "git clean -f deletes untracked files for good. Ask me."
grep -qE 'git[^;&|]*branch[^;&|]*-D' <<<"$cmd" && block "branch -D deletes unmerged work. Use -d, or ask me."
grep -qE 'git[^;&|]*push[^;&|]*[ :](main|master)( |$)' <<<"$cmd" && block "pushing to main skips review. Push a branch and open a PR."
grep -qE 'git[^;&|]*commit[^;&|]*--no-verify' <<<"$cmd" && block "--no-verify skips the checks. Fix what they catch instead."

# The branch checked out in the repo the command runs in: `git -C <path>` overrides the session's folder.
current_branch() {
  local dir="${cwd:-.}" cpath
  cpath="$(grep -oE 'git +-C +[^ ;&|]+' <<<"$cmd" | head -1 | sed -E 's/^git +-C +//; s/^["'\'']//; s/["'\'']$//' || true)"
  if [ -n "$cpath" ]; then
    case "$cpath" in
      /*) dir="$cpath" ;;
      "~"*) dir="$HOME${cpath#\~}" ;;
      *) dir="$dir/$cpath" ;;
    esac
  fi
  git -C "$dir" branch --show-current 2>/dev/null || true
}

if grep -qE '(^|[;&| ])git[^;&|]* commit( |$)' <<<"$cmd"; then
  branch="$(current_branch)"
  case "$branch" in
    main | master) block "you're on $branch. Create a branch first: git switch -c <name>." ;;
  esac
fi

# A push that doesn't name a branch (git push, git push origin HEAD) pushes the current one.
if grep -qE '(^|[;&| ])git[^;&|]* push( |$)' <<<"$cmd"; then
  branch="$(current_branch)"
  case "$branch" in
    main | master) block "you're on $branch, so this push could update $branch and skip review. Switch to your branch first." ;;
  esac
fi

exit 0
