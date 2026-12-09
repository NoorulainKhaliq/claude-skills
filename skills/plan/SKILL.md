---
name: plan
description: Research a task and write the plan to PLAN.md before any code is written. Use at the start of every feature or bug fix.
argument-hint: <what to build or fix>
---

# Plan

Write the plan for: $ARGUMENTS

The plan lives in `PLAN.md` at the repo root, not in the chat. Any new session must be able to continue from it alone.

## Steps

1. **Read `~/.claude/LESSONS.md`** and note any lesson that applies.
2. **Research, cheapest first.** Stop as soon as a question is answered.
   - The README and docs in the repo.
   - **`repo-researcher`**, one per repo the task touches, in parallel. Give each the task and the repo path. For a small change in code you already know, targeted reads are enough.
   - Ask me. Never guess a name, a rule or a behavior; mark it **Open question** instead.
3. **Write `PLAN.md`** with these sections:
   - **Goal**: one or two sentences.
   - **Approach**: the design, and why it beats the simplest alternative.
   - **Context map**: the researchers' findings (entry points, closest example, test patterns, traps) with `path:line`. Later steps read this instead of exploring again.
   - **Files to change**.
   - **Edge cases**: a table of case → expected behavior → test. Check each item on `~/.claude/HUNT-LIST.md` and add a row for every one that applies.
   - **Steps**: a checklist (`- [ ]`). Each step is small enough to commit on its own and names its test.
   - **Open questions**: anything you couldn't confirm.
4. **Get it attacked.** Run `plan-critic` on `PLAN.md`. Put each finding you accept into the plan; list the ones you reject with a reason.
5. **Stop.** Show me the plan and wait for approval. When I approve, create `.plan-approved` at the repo root. In repos with a `.plan-guard` file, the plan-guard hook blocks edits until that file exists.

If the plan turns out to be wrong during `/build`, come back here and revise `PLAN.md`. Don't patch around it.
