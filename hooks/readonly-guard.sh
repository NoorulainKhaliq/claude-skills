#!/usr/bin/env bash
# PreToolUse(Bash) hook for read-only agents (reviewers, researchers).
# Allow-list: only commands that read code, read git history, or run tests and
# linters without fixing anything. Everything else is blocked.
# Blocking = exit 2; the stderr message is shown to the agent.

set -euo pipefail

input="$(cat)"
cmd="$(jq -r '.tool_input.command // empty' <<<"$input")"
[ -z "$cmd" ] && exit 0

block() {
  echo "Blocked: read-only agent. $1 Report what you'd change instead of changing it." >&2
  exit 2
}

# Harmless redirections are fine; anything else writing to a file is not.
stripped="$(sed -E 's/[0-9]?>&[0-9]//g; s/[0-9]?>[[:space:]]*\/dev\/null//g' <<<"$cmd")"
if grep -q '>' <<<"$stripped"; then block "Redirecting output into a file writes to disk."; fi
if grep -qE '\$\(|`' <<<"$stripped"; then block "Command substitution isn't allowed here."; fi

check_segment() {
  local seg="$1" first rest
  # drop leading VAR=value assignments
  seg="$(sed -E 's/^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*//' <<<"$seg")"
  first="$(awk '{print $1}' <<<"$seg")"
  rest="$(cut -s -d' ' -f2- <<<"$seg")"
  [ -z "$first" ] && return 0

  case "$first" in
    ls | cat | head | tail | wc | grep | rg | pwd | echo | sort | uniq | jq | diff | file | stat | tree | which | true) ;;
    find)
      if grep -qE -- '-(delete|exec|execdir|ok|fprint)' <<<"$rest"; then block "find -delete/-exec can change files."; fi ;;
    git)
      local sub
      sub="$(awk '{for (i=1;i<=NF;i++) { if ($i == "-C" || $i == "-c") { i++; continue } if ($i !~ /^-/) { print $i; exit } }}' <<<"$rest")"
      case "$sub" in
        diff | log | show | status | grep | blame | rev-parse | ls-files | shortlog | describe | merge-base | rev-list | cat-file) ;;
        branch)
          if grep -qE -- '(^| )-(d|D|m|M|c|C|f)( |$)|--(delete|move|copy|force|set-upstream)' <<<"$rest"; then block "git branch can only list here."; fi ;;
        *) block "git $sub can change the repo." ;;
      esac ;;
    bundle)
      if ! grep -qE '^exec (rspec|rubocop|rake (spec|test))' <<<"$rest"; then block "Only 'bundle exec rspec/rubocop' are allowed."; fi
      if grep -qE -- '(^| )(-a|-A|--autocorrect|--autocorrect-all|--auto-correct)( |$)' <<<"$rest"; then block "rubocop autocorrect rewrites files."; fi ;;
    rspec | pytest) ;;
    rubocop)
      if grep -qE -- '(^| )(-a|-A|--autocorrect|--autocorrect-all|--auto-correct)( |$)' <<<"$rest"; then block "rubocop autocorrect rewrites files."; fi ;;
    npm | yarn | pnpm)
      if ! grep -qE '^(test|run (test|lint|typecheck))( |$)' <<<"$rest"; then block "Only test, lint and typecheck scripts are allowed."; fi ;;
    npx)
      if ! grep -qE '^(jest|vitest|eslint|tsc)( |$)' <<<"$rest"; then block "Only jest, vitest, eslint and tsc are allowed."; fi
      if grep -qE -- '--fix' <<<"$rest"; then block "--fix rewrites files."; fi
      if grep -qE '^tsc' <<<"$rest" && ! grep -qE -- '--noEmit' <<<"$rest"; then block "tsc needs --noEmit here."; fi ;;
    dotnet)
      if ! grep -qE '^(test|build)( |$)' <<<"$rest"; then block "Only 'dotnet test' and 'dotnet build' are allowed."; fi ;;
    go)
      if ! grep -qE '^(test|vet)( |$)' <<<"$rest"; then block "Only 'go test' and 'go vet' are allowed."; fi ;;
    cargo)
      if ! grep -qE '^(test|check|clippy)( |$)' <<<"$rest"; then block "Only cargo test/check/clippy are allowed."; fi ;;
    *) block "'$first' isn't on the read-only allow-list." ;;
  esac
}

while IFS= read -r segment; do
  check_segment "$segment"
done < <(sed -E 's/(\&\&|\|\||;|\|)/\n/g' <<<"$cmd")

exit 0
