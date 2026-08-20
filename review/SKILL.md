# Review

Review changed code. Which steps apply depends on **what is being reviewed**:

- **A GitHub PR** — when a PR link is provided or a PR number is referenced. Review the **diff on GitHub** (`gh pr diff <n>`). This is someone else's change; the goal is review feedback, not a local build. **Do NOT clone or check out the PR**, and **do NOT run the linter or tests locally** (CI does that on the PR). Skip steps 3–4. Anchor every finding to the file + line as it appears in the PR diff (use the PR head SHA, not a locally-edited copy — local edits shift line numbers). **Never post comments to GitHub directly** — always present each finding as a suggestion with the exact file + line number for the user to add the comment themselves.
- **The local project** — when no PR is referenced. Review the working tree of the project the skill is invoked in, then run the linter (step 3) and full test suite (step 4). Everything must pass before moving to `/pr`.

## Discussion protocol

Read `~/.claude/commands/DISCUSSION-PROTOCOL.md` and follow it whenever raising decisions,
ambiguities, or problems with the user. One issue at a time — never a list.

## Run both reviewers

`/review` owns the review gate. Nothing downstream re-runs it — `/pr` assumes this already happened,
so both reviewers must run here, before any commits exist.

For the code-review portion (step 2 below), run **both** of these instead of reviewing inline:

1. the **`pi-code-review`** skill — the team review standard
2. the **`pr-reviewer`** subagent via the Agent tool

Run them on the exact code that will go up. If the branch is behind its base, merge the base in first.

- If the user passed a GitHub PR number or URL, hand it to the agent to review that PR **from the GitHub diff (no clone)**.
- Otherwise, invoke the agent with no PR reference so it reviews the current local branch diff.

Merge both reviewers' findings, deduplicating anything they both caught, and use that as the basis for step 2. For local-project reviews, fix 🔴 blocking issues automatically, then work through the remaining 🟡/🔵 findings with the user **one at a time** per the Review Findings rule in step 2, and continue with the linter and test steps once they're resolved. For PR reviews, surface findings as review feedback (don't edit the author's code) — again one at a time — and stop after step 2. The reviewers must **never post comments to the PR** — findings come back to the user with file + line anchors only.

## Steps

### 1 — Gather Changes

**PR review** (PR link/# given) — pull the diff from GitHub, don't clone:

```bash
gh pr diff <number>
gh pr view <number>
```

**Local project review** (no PR given):

```bash
git diff
git diff --cached
git status
```

### 2 — Code Review Checklist

Go through every changed file and evaluate:

- [ ] **Correctness** — Does the logic do what it's supposed to?
- [ ] **Edge cases** — Are boundary conditions handled?
- [ ] **Security** — No secrets, injection vectors, or unsafe patterns?
- [ ] **Naming** — Are variables/functions named clearly?
- [ ] **Dead code** — No commented-out code, unused imports, or leftover debugging?
- [ ] **Consistency** — Does it match the patterns already in the codebase?
- [ ] **Types** — Are types correct and specific (no unnecessary `any`)?
- [ ] **Error handling** — Are errors handled where they should be?
- [ ] **Tests** — Are new/changed behaviors covered by tests?

If critical issues are found, **fix them automatically** and show what was fixed.
Everything else goes through the one-at-a-time rule below — never a batched list.

#### Review Findings

When a review discovers multiple problems:

Do not present all findings at once.

Rank findings internally by severity and dependency.

Discuss the highest-priority finding first.

Fully determine:
- whether it is actually a defect
- expected behavior
- required fix
- impact on tickets/plan/tests

before presenting the next finding.

After resolving it, say:

"This issue is resolved. I have additional review findings. Ready for the next one?"

### 3 — Run Linter

**Skip this step for PR reviews** — don't build the author's branch locally; CI lints the PR. Linter and tests run only for local-project reviews.

Run whatever linter the repo uses. Check `package.json`, `Gemfile`, `Makefile`, etc. to find the right command.

Examples:
- `npm run lint` / `npx eslint`
- `rubocop -a`
- `golangci-lint run`

Fix any linting issues automatically.

### 4 — Run Tests

**Skip this step for PR reviews** (see step 3). For local-project reviews, run the full test suite for the repo.

Examples:
- `npm test`
- `bundle exec rspec`
- `go test ./...`

If tests fail:
- Show the failure output
- Attempt to fix
- Re-run to confirm

**Do not proceed until all tests pass.**

### 5 — Report

```
## Review Summary

**Files changed:** <count>
**Lines:** +<added> / -<removed>

### Code Review
- <issues found and fixed, or "clean">

### Linter        (local-project reviews only)
- <passed / issues fixed>

### Tests         (local-project reviews only)
- <all passed / failures and fixes>
```

For **PR reviews**, drop the Linter/Tests sections. This report is a recap of findings already worked through one at a time in step 2 — not the first time the user sees them. Give each its severity (🔴/🟡/🔵) and exact file + line anchor so the user can add the comment themselves. Never post to GitHub directly. Don't suggest `/pr`.

For **local-project reviews**, only suggest running `/pr` when everything is green.
