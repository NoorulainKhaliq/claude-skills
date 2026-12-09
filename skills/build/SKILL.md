---
name: build
description: Implement an approved PLAN.md one step at a time, with a test and a commit per step. Use after /plan is approved.
---

# Build

Work through the unchecked steps in `PLAN.md`, one at a time.

If `.plan-approved` does not exist, stop and tell me to run `/plan` first.

## For each step

1. Write the test first, and run it to see it fail.
2. Write the smallest change that makes it pass.
3. Run the tests for what you touched, and the linter.
4. **If the step is risky**, run `step-reviewer` on it before committing. Risky means: a migration or data change, auth or permissions, money or quantities, deleting data, an external API, event or schema contract, or code that can run concurrently. Give it the step and the kind of risk. Fix every `critical` finding, re-run the tests, and run it again until it passes; if it fails twice, stop and ask me. Most steps aren't risky; don't run it on those.
5. Commit with a one-line Conventional Commit message (`feat: …`, `fix: …`, `test: …`). No AI co-author lines.
6. Tick the step in `PLAN.md`.

## Stop and ask me when

- the code disagrees with the plan, or the plan turns out to be wrong
- you need a new dependency, a migration, or a file the plan doesn't list
- the same fix has failed twice
- the change can't be undone with `git revert`

Otherwise, make the small decisions yourself and keep going.
