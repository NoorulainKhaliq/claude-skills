# PR

Create commits and draft a PR description. No pushing — that's `/ship`.

## Steps

### 1 — Sync with Remote

Check if the branch exists on the remote:

```bash
git fetch
git branch -r | grep $(git branch --show-current)
```

If it exists, pull latest to avoid conflicts:

```bash
git pull
```

### 2 — Analyze Changes

```bash
git diff
git diff --cached
git status
```

### 3 — Create Commits

Stage and commit changes in a way that **tells a story**. A reviewer clicking through the commits should understand the progression of the work.

Rules:
- Use **Conventional Commits** format: `type(scope): short summary`
- Types: `feat`, `fix`, `refactor`, `chore`, `docs`, `test`, `style`, `perf`
- Keep messages **succinct** — not overly long
- Each commit is a logical unit of change, not a random checkpoint
- Never stage `.env` files or anything with secrets/credentials
- Do NOT use `--no-verify`

If all changes belong in one commit, that's fine. If the work has distinct steps, split them into commits that tell the story.

**Show proposed commit(s) to the user and wait for approval before committing.**

### 4 — Draft PR Description

Write a freeform PR description covering:

- **What** this PR does (summary)
- **Changes** made (key details)
- **Testing** notes (how to verify)
- Shortcut ticket link if available

### 5 — Show Draft

Present the full draft to the user:

```
## Commits
- <hash> <message>
- <hash> <message>

## PR Description
<draft description>
```

**Wait for user approval or edits before proceeding.**

Tell the user to run `/ship` when ready to push and open the PR.
