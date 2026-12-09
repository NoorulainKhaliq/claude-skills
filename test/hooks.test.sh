#!/usr/bin/env bash
# Feeds fake tool calls to each hook and checks it blocks (exit 2) or allows (exit 0).
# Run: bash test/hooks.test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
pass=0
fail=0

expect() { # expect <want-exit> <hook> <description> <json>
  local want="$1" hook="$2" desc="$3" json="$4" got
  printf '%s' "$json" | bash "$here/hooks/$hook" >/dev/null 2>&1
  got=$?
  if [ "$got" = "$want" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    echo "FAIL [$hook] $desc: want exit $want, got $got"
  fi
}

bash_call() { jq -cn --arg c "$1" --arg d "${2:-/tmp}" '{tool_name:"Bash", cwd:$d, tool_input:{command:$c}}'; }
write_call() { jq -cn --arg f "$1" --arg c "${2:-x}" '{tool_name:"Write", tool_input:{file_path:$f, content:$c}}'; }
notebook_call() { jq -cn --arg f "$1" --arg c "$2" '{tool_name:"NotebookEdit", tool_input:{notebook_path:$f, new_source:$c}}'; }

# Abort if there's no scratch dir: with an empty $tmp the git setup below would
# run against whatever repo the tests were started from.
tmp="$(mktemp -d "${TMPDIR:-/tmp}/hooks-test.XXXXXX")" && [ -d "$tmp" ] || { echo "cannot create a temp dir" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT

# --- git-guard --------------------------------------------------------------
expect 2 git-guard.sh "force push"            "$(bash_call 'git push --force origin feat')"
expect 2 git-guard.sh "short force push"      "$(bash_call 'git push -f origin feat')"
expect 2 git-guard.sh "force push with +"      "$(bash_call 'git push origin +feat')"
expect 2 git-guard.sh "force push +HEAD:feat"  "$(bash_call 'git push origin +HEAD:feat')"
expect 2 git-guard.sh "push to master"         "$(bash_call 'git push origin master')"
expect 2 git-guard.sh "reset --hard"          "$(bash_call 'git reset --hard HEAD~1')"
expect 2 git-guard.sh "clean -fd"             "$(bash_call 'git clean -fd')"
expect 2 git-guard.sh "branch -D"             "$(bash_call 'git branch -D old')"
expect 2 git-guard.sh "push to main"          "$(bash_call 'git push origin main')"
expect 2 git-guard.sh "--no-verify"           "$(bash_call 'git commit --no-verify -m x')"
expect 0 git-guard.sh "normal push"           "$(bash_call 'git push -u origin feat-x')"
expect 0 git-guard.sh "branch -d"             "$(bash_call 'git branch -d merged')"
expect 0 git-guard.sh "not git"               "$(bash_call 'ls -la')"

git -C "$tmp" init -q -b main
expect 2 git-guard.sh "commit on main"        "$(bash_call 'git commit -m x' "$tmp")"
expect 2 git-guard.sh "git -C into main"      "$(bash_call "git -C $tmp commit -m x" /)"
expect 2 git-guard.sh "relative git -C, main" "$(bash_call "git -C $(basename "$tmp") commit -m x" "$(dirname "$tmp")")"
expect 2 git-guard.sh "bare push on main"     "$(bash_call 'git push' "$tmp")"
expect 2 git-guard.sh "push HEAD on main"     "$(bash_call 'git push origin HEAD' "$tmp")"
expect 2 git-guard.sh "git -C push on main"   "$(bash_call "git -C $tmp push" /)"
git -C "$tmp" switch -q -c master
expect 2 git-guard.sh "bare push on master"   "$(bash_call 'git push' "$tmp")"
git -C "$tmp" switch -q -c feat
expect 0 git-guard.sh "commit on a branch"    "$(bash_call 'git commit -m x' "$tmp")"
expect 0 git-guard.sh "git -C into a branch"  "$(bash_call "git -C $tmp commit -m x" /)"
expect 0 git-guard.sh "bare push on a branch" "$(bash_call 'git push' "$tmp")"
expect 0 git-guard.sh "push -u on a branch"   "$(bash_call 'git push -u origin feat' "$tmp")"

# --- plan-guard -------------------------------------------------------------
expect 0 plan-guard.sh "outside a git repo"     "$(write_call /tmp/not-a-repo-$$/a.rb)"
expect 0 plan-guard.sh "repo not opted in"      "$(write_call "$tmp/app.rb")"
touch "$tmp/.plan-guard"
expect 2 plan-guard.sh "opted in, no plan"      "$(write_call "$tmp/app.rb")"
expect 2 plan-guard.sh "opted in, nested path"  "$(write_call "$tmp/lib/new/deep.rb")"
expect 0 plan-guard.sh "PLAN.md is editable"    "$(write_call "$tmp/PLAN.md")"
touch "$tmp/.plan-approved"
expect 0 plan-guard.sh "plan approved"          "$(write_call "$tmp/lib/new/deep.rb")"
rm "$tmp/.plan-approved" "$tmp/.plan-guard"

# --- secret-guard -----------------------------------------------------------
expect 2 secret-guard.sh "AWS key in file"    "$(write_call "$tmp/a.rb" 'key = "AKIAABCDEFGHIJKLMNOP"')"
expect 2 secret-guard.sh "GitHub token"       "$(bash_call "export T=ghp_$(printf 'a%.0s' {1..36})")"
expect 2 secret-guard.sh "private key"        "$(write_call "$tmp/k" '-----BEGIN RSA PRIVATE KEY-----')"
expect 0 secret-guard.sh "env var reference"  "$(write_call "$tmp/a.rb" 'key = ENV.fetch("AWS_KEY")')"
expect 0 secret-guard.sh "ordinary command"   "$(bash_call 'bundle exec rspec')"
expect 2 secret-guard.sh "notebook cell"      "$(notebook_call "$tmp/n.ipynb" "key = \"AKIA$(printf 'A%.0s' {1..16})\"")"
expect 0 secret-guard.sh "clean notebook"     "$(notebook_call "$tmp/n.ipynb" 'print(1)')"

# --- readonly-guard ---------------------------------------------------------
expect 0 readonly-guard.sh "git diff"              "$(bash_call 'git diff main...HEAD')"
expect 0 readonly-guard.sh "git log with flags"    "$(bash_call 'git log --oneline main..HEAD')"
expect 0 readonly-guard.sh "git -C log"            "$(bash_call 'git -C /tmp log -1 -- app.rb')"
expect 0 readonly-guard.sh "branch --show-current" "$(bash_call 'git branch --show-current')"
expect 0 readonly-guard.sh "rspec + stderr"        "$(bash_call 'bundle exec rspec spec/a_spec.rb 2>&1 | tail -20')"
expect 0 readonly-guard.sh "rubocop check"         "$(bash_call 'bundle exec rubocop app/models')"
expect 0 readonly-guard.sh "dotnet test"           "$(bash_call 'dotnet test')"
expect 0 readonly-guard.sh "tsc --noEmit"          "$(bash_call 'npx tsc --noEmit')"
expect 0 readonly-guard.sh "grep chain"            "$(bash_call 'grep -rn foo app && ls lib')"
expect 0 readonly-guard.sh "env prefix"            "$(bash_call 'RAILS_ENV=test bundle exec rspec')"
expect 2 readonly-guard.sh "git commit"            "$(bash_call 'git commit -am x')"
expect 2 readonly-guard.sh "git checkout"          "$(bash_call 'git checkout -- app.rb')"
expect 2 readonly-guard.sh "git stash"             "$(bash_call 'git stash')"
expect 2 readonly-guard.sh "branch delete"         "$(bash_call 'git branch -D old')"
expect 2 readonly-guard.sh "redirect to file"      "$(bash_call 'echo hi > app.rb')"
expect 2 readonly-guard.sh "append to file"        "$(bash_call 'cat a >> b')"
expect 2 readonly-guard.sh "sed -i"                "$(bash_call "sed -i 's/a/b/' app.rb")"
expect 2 readonly-guard.sh "rm"                    "$(bash_call 'rm app.rb')"
expect 2 readonly-guard.sh "hidden in a chain"     "$(bash_call 'git diff && rm -rf tmp')"
expect 2 readonly-guard.sh "tee"                   "$(bash_call 'git diff | tee out.txt')"
expect 2 readonly-guard.sh "rubocop -a"            "$(bash_call 'bundle exec rubocop -a')"
expect 2 readonly-guard.sh "eslint --fix"          "$(bash_call 'npx eslint --fix src')"
expect 2 readonly-guard.sh "find -delete"          "$(bash_call 'find . -name "*.tmp" -delete')"
expect 2 readonly-guard.sh "command substitution"  "$(bash_call 'echo $(rm x)')"
expect 2 readonly-guard.sh "python"                "$(bash_call "python3 -c 'open(\"x\",\"w\")'")"

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
