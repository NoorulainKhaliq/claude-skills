# Prep

Set up a working branch and orient on the task. Run this after `/plan`.

## Input

$ARGUMENTS

Optional: ticket ID or branch name hint. If not provided, infer from the current plan context.

## Steps

### 1 — Ensure Main is Up to Date

```bash
git checkout main && git fetch && git pull
```

### 2 — Check for Existing Branch

Check if a branch for this ticket already exists on the remote:

```bash
git branch -r | grep <ticket-id>
```

If it exists, check it out and pull latest:

```bash
git checkout <branch> && git pull
```

If it doesn't exist, proceed to create a new one.

### 3 — Create the Branch

Derive a branch name using the format: `ticket-id-description`

Examples:
- `sc-12345-add-route-optimization`
- `sc-67890-fix-delivery-status-sync`

**Confirm the branch name with the user before creating it.**

```bash
git checkout -b <branch-name>
```

### 4 — Orient

- List the key files relevant to the plan
- Give a brief summary of current state
- Reference the plan phases if available

### 5 — Ready

```
Ready to go.

Branch: <branch-name>
Task: <one-line summary>
Key files: <list>

Run /execute to start building, or /execute <phase> for a specific phase.
```
