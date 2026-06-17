# Ship

Push the branch and open a draft PR. Run this after `/pr`.

## Steps

### 1 — Push

Push the branch to the remote:

```bash
git push -u origin HEAD
```

If the branch already exists on the remote and needs a force push, **ask for confirmation first**.

### 2 — Create or Update the PR

Check if a PR already exists for this branch:

```bash
gh pr view --json title,body,url,number 2>/dev/null
```

#### If a PR exists:

1. Pull the existing title and body
2. Update both to reflect **all changes currently in the PR** (not just the latest commit)
3. Edit the PR:
   ```bash
   gh pr edit <number> --title "<title>" --body "<body>"
   ```

#### If no PR exists:

Create a **draft** PR:

```bash
gh pr create --draft --title "<title>" --body "<body>"
```

### 3 — Show Draft to User

Present the PR URL and description. **Wait for user approval before finalizing.**

### 4 — Finalize

On user approval:
- Mark the PR as ready for review (remove draft status)
- Move the Shortcut ticket to **Review** state

### 5 — Summary

```
## Shipped

- Branch: <branch-name>
- Commits: <count>
- PR: <PR URL>
- Ticket: moved to Review
```
