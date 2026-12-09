---
name: pr
description: Push the branch and open a draft pull request with a clear description. Use after /review passes.
disable-model-invocation: true
---

# PR

1. Confirm `/review` ran on the current commit and the checks pass. If not, run it first.
2. Make sure the branch is up to date with `main` (merge, never rebase and force-push).
3. Show me the commits and the PR description, and wait for my go before pushing.
4. Push and open a **draft** PR with `gh pr create --draft`.

## The description

- **What** changed and **why**, in plain words, for a reviewer who hasn't seen the plan.
- **How to test** it.
- **Risks**: migrations, data changes, anything hard to roll back.
- Nothing from `PLAN.md`, `LESSONS.md` or local paths. Those stay on this machine.
