---
name: review
description: Review the branch in a loop with independent reviewers until it's clean, then log what was caught. Use before opening a PR.
---

# Review

1. **Checks first.** Run the full test suite and the linter. Fix failures before any review.

2. **Review panel.** Run both in parallel, each with fresh context:
   - `correctness-reviewer`: does the branch do everything `PLAN.md` says, with a test for every edge case?
   - `diff-reviewer`: bugs, security and failure modes, read without the plan first.

3. **Triage** every finding as **must fix**, **should fix** or **skip**, with a one-line reason for each skip. Show me the list.

4. **Fix the class, not the site.** When a finding is a pattern, search for every other place it occurs and fix those too. Commit the fixes, then re-run the tests and linter.

5. **Check the fixes.** Run `fix-reviewer` with the findings and the fix commit range.

6. **Loop.** Re-run, fresh, every reviewer that reported a must-fix (correctness, diff or fix) on the current code. Repeat steps 3 to 6 until all of them say `VERDICT: pass`.
   - **Stop after 3 rounds** and ask me.
   - **Stop-loss:** if the fixes keep growing (more fix commits than feature commits, or the same kind of finding twice), stop. The plan is probably wrong: go back to `/plan`.

7. **Learn.** For each real finding, append one line to `~/.claude/LESSONS.md` saying which layer should have caught it:

   `- <date> · <what went wrong> → caught by <reviewer>, should have been caught by <plan | build | hunt list> → <the check to add>`

   When the same lesson shows up twice, promote it to `~/.claude/HUNT-LIST.md` (keep that at 15 items or fewer). Keep `LESSONS.md` under 30 lines.

## After the PR is open

When a human reviewer finds something the loop missed, log it to `LESSONS.md` the same way. Those misses are the most valuable lessons.
