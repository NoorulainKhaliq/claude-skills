# Review

Self-review all changed code, run linter, and run the full test suite. Everything must pass before moving to `/pr`.

## Delegate the code review to the pr-reviewer agent

For the code-review portion (step 2 below), delegate to the **`pr-reviewer`** subagent via the Agent tool instead of reviewing inline:

- If the user passed a GitHub PR number or URL, hand it to the agent to review that PR.
- Otherwise, invoke the agent with no PR reference so it reviews the current local branch diff.

Use the agent's findings as the basis for step 2 — fix 🔴 blocking issues automatically, present 🟡/🔵 findings to the user. Then continue with the linter and test steps yourself.

## Steps

### 1 — Gather Changes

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
If only suggestions, present them and ask if the user wants them addressed.

### 3 — Run Linter

Run whatever linter the repo uses. Check `package.json`, `Gemfile`, `Makefile`, etc. to find the right command.

Examples:
- `npm run lint` / `npx eslint`
- `rubocop -a`
- `golangci-lint run`

Fix any linting issues automatically.

### 4 — Run Tests

Run the full test suite for the repo.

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

### Linter
- <passed / issues fixed>

### Tests
- <all passed / failures and fixes>
```

Only suggest running `/pr` when everything is green.
