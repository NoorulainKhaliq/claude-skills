# PR

Create commits and draft a PR description. No pushing — that's `/ship`.

**Do not run a code review here.** `/review` owns the review gate and runs both the `pi-code-review`
skill and the `pr-reviewer` agent before any commits exist. If `/review` has not been run on this
change, stop and run it first rather than reviewing inline — findings belong in the original commits,
not in trailing "fix review finding" commits.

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

### 4 — Assess Deployment Risk

**Every PR gets this assessment.** The standing goal is a PR that is **mergeable independently
without breaking FE or BE**. Do this before drafting the description — the answer belongs in it.

Migrations run automatically on merge. Do **not** write caveats about migration-vs-code deploy
ordering; that is handled. The question is what breaks the moment this lands.

Work through:

- **What breaks on merge, if anything?** Check the actual diff, don't assume.
- **Does the GraphQL schema change?** If yes it is FE-coupled — a new enum value, union member,
  or required field breaks FE codegen builds as soon as it is live, feature flag or not.
- **Does an existing code path change behaviour?** New validations and callbacks are only inert if
  nothing writes the columns they guard. Verify rather than assert.
- **Name collisions** for new scopes, enums and methods.
- **Migration safety** — reversible, and no table rewrite or long lock on a large table.

If the PR genuinely cannot stand alone, that is fine — **coordinate the release, don't merge blind.**
State the order explicitly. The usual shape: FE would break on a schema change, so merge BE first,
regenerate the schema, then merge FE straight after.

### 5 — Draft PR Description

Write a freeform PR description covering:

- **What** this PR does (summary)
- **Changes** made (key details)
- **Deployment risk** — what breaks on merge, and any required release coordination. Say "merges
  independently, nothing reads or writes this yet" when that is the honest answer.
- **Testing** notes (how to verify)
- Shortcut ticket link if available

### 6 — Show Draft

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
