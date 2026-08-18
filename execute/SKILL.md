# Execute

Write code for a phase of the plan. No commits, no pushing — just code.

## Discussion protocol

Read `~/.claude/commands/DISCUSSION-PROTOCOL.md` and follow it whenever raising decisions,
ambiguities, or problems with the user. One issue at a time — never a list.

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

#### Implementation Discoveries

During implementation, continuously compare discoveries against the approved plan.

If implementation reveals:

- an undocumented caller
- an additional state
- a new failure mode
- an unexpected dependency
- behavior inconsistent with the ticket
- an additional permission case
- an additional data mutation
- an API/schema incompatibility
- a requirement that cannot be satisfied as written

do not silently handle it as a local implementation decision.

Record it as a discovered constraint.

Determine whether it changes:
1. the implementation plan,
2. acceptance criteria,
3. another ticket,
4. required tests,
5. scope.

Update the plan before proceeding when the discovery materially affects behavior.

#### Discovered Constraints

Maintain a running list during implementation:

- discovery
- evidence/source
- impact
- action taken
- whether plan/ticket/tests were updated

Do not discard discoveries after resolving them locally.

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

Discovered constraints:
- <discovery> — <evidence> — <impact> — <action> — <plan/ticket/tests updated?>

Next: Run /review to check the changes, run linter, and run tests.
```
