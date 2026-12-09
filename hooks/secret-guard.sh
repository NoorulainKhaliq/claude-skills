#!/usr/bin/env bash
# PreToolUse(Edit|Write|MultiEdit|NotebookEdit|Bash): block writing anything that
# looks like a secret into a file, a notebook cell, a commit message or a command.
# Blocking = exit 2; the stderr message is shown to Claude.

set -euo pipefail

input="$(cat)"
text="$(jq -r '[.tool_input.content, .tool_input.new_string, .tool_input.new_source, .tool_input.command, (.tool_input.edits // [] | .[].new_string)] | map(select(. != null)) | join("\n")' <<<"$input")"
[ -z "$text" ] && exit 0

patterns=(
  'AKIA[0-9A-Z]{16}'                         # AWS access key id
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'       # private keys
  'gh[pousr]_[A-Za-z0-9]{36,}'               # GitHub tokens
  'github_pat_[A-Za-z0-9_]{40,}'             # GitHub fine-grained tokens
  'sk-ant-[A-Za-z0-9_-]{20,}'                # Anthropic API keys
  'sk_live_[A-Za-z0-9]{20,}'                 # Stripe live keys
  'xox[abposr]-[A-Za-z0-9-]{10,}'            # Slack tokens
)

for p in "${patterns[@]}"; do
  if grep -qE -e "$p" <<<"$text"; then
    echo "Blocked: this looks like it contains a secret (matched: $p). Use an environment variable or a gitignored file instead, and never paste real keys into code." >&2
    exit 2
  fi
done

exit 0
