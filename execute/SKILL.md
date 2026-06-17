# Execute

Write code for a phase of the plan. No commits, no pushing — just code.

## Input

$ARGUMENTS

- `/execute 2` — execute phase 2
- `/execute` — execute the next unfinished phase (or all phases if single-ticket work)

## Steps

### 1 — Load the Plan

Read the current plan. If no plan exists, tell the user to run `/plan` first.

### 2 — Identify the Phase

- If a phase number was given, execute that phase
- If no argument, determine the next unfinished phase
- If all phases are done, tell the user

### 3 — Execute

- Follow the plan for the specified phase exactly
- Write the code changes described in the plan
- Stay within scope — do not add anything beyond what the phase calls for
- If something in the plan doesn't make sense once you're in the code, stop and ask rather than guessing

### 4 — Write Tests

- Write tests for the new/changed behavior
- Follow existing test patterns in the repo
- Cover the key paths — don't over-test obvious things

### 5 — Report

When the phase is complete, output:

```
Phase <N> complete: <phase name>

Changes:
- <file> — <what changed>
- <file> — <what changed>

Tests:
- <test file> — <what's covered>

Next: Run /review to check the changes, run linter, and run tests.
```
