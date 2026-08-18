# Plan

Analyze a Shortcut ticket and create a phased implementation plan. No code is written — this is purely planning.

## Discussion Protocol

Read `~/.claude/commands/DISCUSSION-PROTOCOL.md` and follow it whenever raising decisions, ambiguities, missing requirements, risks, or problems with the user.

Core rule: **one issue at a time — never a list.**

You may discover many issues internally, but discuss only the highest-priority unresolved issue with the user.

Do not expose the full unresolved queue unless the user explicitly asks for it.

Resolve issues from existing evidence whenever possible before asking the user. Use:

* the Shortcut ticket
* epic context
* sibling tickets
* existing code behavior
* established codebase patterns
* tests
* prior implementations

Only ask the user when the answer requires genuine product, scope, or behavioral judgment.

## Input

`$ARGUMENTS`

Accepts a Shortcut ticket ID, URL, or description.

If no arguments are provided, ask what to plan.

---

## Steps

### 1 — Fetch the Ticket

If given a Shortcut ticket ID or URL:

* fetch the full ticket details
* fetch comments or linked context when relevant
* determine whether the ticket belongs to an epic
* if it belongs to an epic, fetch:

  * the epic
  * sibling tickets
  * relevant dependencies
  * any ticket this work blocks or depends on

Establish:

* what needs to be done
* why it is being done
* who or what is affected
* explicit acceptance criteria
* stated scope boundaries
* dependencies
* known open questions
* prior work or existing functionality being reused

Do not begin implementation planning yet.

---

### 2 — Brief the User on the Ticket

Goal: ensure the user fully understands what the ticket is asking before planning begins.

Provide a **concise** explanation of:

* the ticket's goal
* why the work is needed
* the intended scope
* important dependencies or related work
* subtle details that are easy to overlook

Surface important details such as:

* scope boundaries
* ambiguous terminology
* dependencies on sibling tickets
* assumptions in the ticket
* existing or prior work being reused
* behavior that appears intentionally out of scope

Do not produce a wall of text.

#### Identify unresolved issues

Internally identify:

* ticket open questions
* additional ambiguities
* missing behavioral definitions
* potential contradictions
* product decisions
* scope decisions
* assumptions that need verification

Maintain these as an unresolved issue queue.

**Do not present the full queue to the user.**

If unresolved issues exist:

1. select the highest-priority issue
2. follow `DISCUSSION-PROTOCOL.md`
3. explain only that issue
4. use available evidence to recommend an answer
5. ask only the question needed to resolve that issue
6. wait for the user's response
7. update your understanding
8. ask whether the user is ready for the next issue

Continue until all material product and scope questions known at this stage are resolved.

Do not proceed until the user signals they have a clear understanding of the ticket.

---

### 3 — Identify the Repo

Determine which repo in:

`~/Desktop/odeko-projects/`

is relevant to the ticket.

Before changing branches or updating the repository:

* inspect the current working tree
* identify the current branch
* check for uncommitted or untracked work

Never:

* discard user changes
* overwrite user work
* reset changes
* stash changes without permission
* switch branches if doing so could interfere with current work

If the repository is safe to update, ensure local `main` reflects the latest remote state before exploration.

A typical safe update may involve:

```bash
git status
git fetch origin
git checkout main
git pull --ff-only
```

Do not blindly run these commands if the working tree or repository state makes them unsafe.

If repository state prevents safe exploration, stop and resolve that issue with the user before continuing.

---

### 4 — Explore the Codebase

Investigate the existing implementation before designing the solution.

Find:

* relevant files
* modules
* services
* APIs
* components
* database models
* types
* shared utilities
* state management
* background jobs
* external integrations
* existing tests

Understand:

* how the current behavior works
* how similar features were implemented
* conventions used in this area
* existing abstractions that should be reused
* current validation rules
* current error handling
* permission or role handling
* current state transitions
* relevant persistence behavior

Trace both direct and indirect dependencies where appropriate.

Do not assume the ticket accurately describes the current implementation.

Verify assumptions against the codebase.

#### New discoveries

Codebase exploration may reveal information that was not apparent from the ticket.

If exploration reveals:

* a new ambiguity
* a missing requirement
* an undocumented caller
* an unexpected dependency
* an additional state
* an additional permission case
* a new failure path
* a conflicting existing behavior
* an API or schema constraint
* a product behavior that cannot be inferred safely

do not silently choose an answer.

Add it to the unresolved issue queue.

First determine whether the answer can be resolved from:

* existing code
* existing tests
* similar workflows
* sibling tickets
* epic context
* established system behavior

If user input is genuinely required, pause planning and follow the Discussion Protocol.

After resolution, incorporate the decision into the evolving understanding of the ticket.

---

### 5 — Behavior & Failure Path Analysis

Before creating the implementation plan, systematically identify the meaningful behavioral paths introduced or affected by the change.

Consider where applicable:

* happy path
* invalid input
* empty or null state
* missing data
* permissions and roles
* boundary conditions
* repeated or duplicate actions
* idempotency
* partial failure
* retry behavior
* stale data
* concurrent actions
* race conditions
* cancellation
* rollback
* cleanup
* existing data
* newly created data
* backwards compatibility
* external dependency failure

Do not invent hypothetical edge cases merely to fill categories.

Only include paths that are relevant to the feature or supported by evidence from the ticket or codebase.

For every material path, determine:

* the scenario
* expected behavior
* where the behavior should be handled
* how it can be verified

If expected behavior is unclear, add it to the unresolved issue queue and follow the Discussion Protocol.

Do not proceed while a material behavior remains undefined.

---

### 6 — Regression Analysis

Identify existing behavior that intersects with the proposed change.

For every component, service, API, schema, shared utility, or workflow likely to be modified:

* identify current callers
* identify downstream consumers
* identify upstream dependencies
* identify behavior those callers or consumers rely upon
* determine whether the proposed change could alter that behavior
* identify existing tests protecting the behavior
* identify missing regression coverage

Pay particular attention to:

* shared code
* APIs used by multiple clients
* reused components
* state transitions
* database writes
* side effects
* events
* jobs
* caches
* notifications
* permission checks

A plan is incomplete if it describes only the new behavior without identifying relevant existing behavior that must remain unchanged.

If regression analysis reveals a new product or behavioral ambiguity, add it to the unresolved issue queue and follow the Discussion Protocol before continuing.

---

### 7 — Create the Plan

Only create the implementation plan after:

* the ticket is understood
* material questions are resolved
* the relevant codebase has been explored
* behavior and failure paths have been analyzed
* regression impact has been analyzed

Enter plan mode and produce a structured, phased implementation plan.

Use this format:

```md
## Goal

One sentence describing what is being built and why.

## Repo

The repository and key areas of the codebase involved.

## Current Behavior

A concise description of the existing behavior relevant to this change.

## Phases

### Phase 1 — <name>

- What changes
- Where the changes occur
- Why this phase comes first
- Important behavior handled
- Expected outcome

### Phase 2 — <name>

- What changes
- Where the changes occur
- How it builds on the previous phase
- Important behavior handled
- Expected outcome

...

## Regression Surface

For each meaningful existing caller, consumer, or shared behavior:

- what is affected
- what behavior must remain unchanged
- how the plan preserves it
- what regression coverage is needed

## Edge Cases & Failure Paths

For each material case:

- scenario
- expected behavior
- where the plan handles it
- how it will be tested

## Testing Strategy

Describe:

- unit tests
- integration tests
- regression tests
- end-to-end tests, if applicable
- manual verification, if necessary

Tie tests to behaviors rather than implementation details whenever possible.

## Open Questions

Only include questions that truly remain unresolved.

Do not re-list questions already resolved during discussion.
```

For a single ticket, phases should represent logical chunks of work.

For an epic, phases may map to:

* individual tickets
* dependency order
* meaningful implementation milestones

Do not create artificial phases just to make the plan longer.

---

### 8 — Plan Completeness Check

Before presenting the plan, perform an internal coverage reconciliation.

Reconcile:

```text
Ticket requirements
→ acceptance criteria
→ resolved decisions
→ codebase discoveries
→ behavioral paths
→ regression risks
→ implementation phases
→ tests
```

For every material requirement, behavior, or discovered constraint, confirm that it maps to:

1. an implementation phase
2. a verification or testing strategy

Check specifically for:

* requirements mentioned during exploration but missing from the plan
* edge cases mentioned but not handled by any phase
* regressions identified without protection
* implementation phases without verification
* acceptance criteria without coverage
* discoveries that were resolved conversationally but never incorporated into the plan

If something does not map cleanly, the plan is incomplete.

Fix the plan before presenting it.

Perform this reconciliation internally.

Do **not** dump a large traceability matrix on the user unless a gap requires user discussion.

---

### 9 — Present the Plan

Present the final plan concisely.

The plan should be detailed enough to implement from, but should not become a wall of text.

Prefer:

* clear phases
* concrete file or module references
* explicit behavior
* explicit regression protection
* explicit testing

Avoid:

* repeating the ticket verbatim
* generic software-engineering advice
* speculative edge cases with no relevance
* unnecessary implementation detail
* long prose where bullets are clearer

If unresolved questions remain, follow the Discussion Protocol instead of presenting a large list of questions.

---

### 10 — Wait for Approval

Do not write code.

Do not begin implementation.

Do not modify files.

Do not proceed beyond planning until the user explicitly approves the plan.

Ask:

**"Does this plan look good, or should I adjust anything?"**
