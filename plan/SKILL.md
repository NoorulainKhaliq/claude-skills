# Plan

Analyze a Shortcut ticket and create a phased implementation plan. No code is written — this is purely planning.

## Discussion protocol

Read `~/.claude/commands/DISCUSSION-PROTOCOL.md` and follow it whenever raising decisions,
ambiguities, or problems with the user. One issue at a time — never a list.

## Input

$ARGUMENTS

Accepts a Shortcut ticket ID, URL, or description. If no arguments provided, ask what to plan.

## Steps

### 1 — Fetch the Ticket

- If given a Shortcut ticket ID or URL, fetch the full ticket details
- Check if the ticket is part of an epic — if so, fetch the epic and sibling tickets for context
- Summarize: what needs to be done and why

### 2 — Brief the User on the Ticket

Goal: ensure the user fully understands what the ticket is asking before planning begins.

- Surface anything in the ticket that's easy to overlook: subtle scope boundaries, dependencies on other tickets, ambiguous terms, prior work being reused
- List the ticket's "Open questions" and any additional ones you noticed
- Ask the user to confirm their understanding and answer the open questions

Do NOT proceed until the user signals they have a clear picture.

### 3 — Identify the Repo

- Determine which repo in `~/Desktop/odeko-projects/` is relevant to this ticket
- Pull latest main:
  ```bash
  cd ~/Desktop/odeko-projects/<repo> && git checkout main && git pull
  ```

### 4 — Explore the Codebase

- Find the relevant files, modules, and patterns already in place
- Understand how similar features were implemented before
- Identify shared utilities, types, or components to reuse
- Note any tests that cover the area being changed

### 5 — Regression Analysis

Before implementation, identify existing behavior that intersects with the proposed change.

For every modified component, service, API, schema, or shared utility:

- identify current callers/consumers
- identify behaviors they rely upon
- determine whether the proposed change alters those behaviors
- identify regression tests that should protect them

A plan is incomplete if it describes only the new behavior without describing relevant existing behavior that must remain unchanged.

### 6 — Create the Plan

Enter plan mode and produce a structured, phased plan:

```
## Goal
One sentence: what we're building and why.

## Repo
Which repo and key areas of the codebase.

## Phases

### Phase 1 — <name>
- What changes and where
- Why this is done first
- Expected outcome

### Phase 2 — <name>
- What changes and where
- How it builds on Phase 1
- Expected outcome

...

## Regression Surface
- Existing callers/consumers touched, the behavior they rely on, and how it stays intact
- Regression tests that must cover it

## Edge Cases & Risks
- Things that could go wrong or need special handling

## Testing Strategy
- What to test and how

## Open Questions
- Anything that needs clarification
```

For a single ticket, phases are logical chunks of work.
For an epic, phases can map to individual tickets or meaningful milestones.

### 7 — Wait for Approval

Present the plan. Do NOT proceed until the user approves or adjusts it.

Ask: **"Does this plan look good, or should I adjust anything?"**
