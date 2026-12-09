# claude-skills

My Claude Code setup: a small, enforced workflow for building software with AI.

```
/plan  →  I approve  →  /build  →  /review  →  /pr
```

## Ideas behind it

- **Plan before code, enforced where it matters.** `/plan` writes `PLAN.md` and has it attacked by a critic agent. In repos that opt in with a `.plan-guard` file, a hook blocks edits until I approve the plan. Other repos and small edits aren't blocked: guarding every edit blocked one-line config changes and made the guard something to work around.
- **Approve intent for code, every change for the guardrails.** Edits to this repo (the rules, skills, agents and hooks themselves) always ask me first, so an agent can't quietly weaken its own guardrails. `~/.claude/` only holds symlinks into here, so the rule targets the repo's real path.
- **The plan is the memory.** Any new session continues from `PLAN.md`, not from chat history.
- **Research once.** `repo-researcher` maps each repo (entry points, closest example, test patterns) into the plan's Context map, and every later step reads that instead of exploring again.
- **Independent, read-only reviewers at each stage.** `plan-critic` attacks the plan before code. `correctness-reviewer` checks every plan step and edge case has code and a test. `diff-reviewer` reads the diff *before* the plan so it doesn't inherit its assumptions. `fix-reviewer` checks each round of fixes, where new bugs usually come from.
- **Review until clean.** `/review` loops with fresh reviewers until they all pass, up to 3 rounds, with a stop-loss that sends a bad plan back to `/plan`.
- **A feedback loop.** Every finding is logged to `LESSONS.md` with the layer that should have caught it; repeat lessons are promoted to `HUNT-LIST.md`, the checklist every reviewer walks.
- **Guardrails as code, with tests.** Hooks block destructive git commands, commits to `main`, and anything that looks like a secret. `test/hooks.test.sh` proves they do.
- **Sandboxed by default.** Shell commands run in the Claude Code sandbox with a network allowlist; pushes and PRs always ask first.

## What's here

| Path | What it is |
|---|---|
| `skills/` | `plan`, `build`, `review`, `pr` |
| `agents/` | `repo-researcher`, `plan-critic`, `step-reviewer` (risky `/build` steps only, before they're committed), `correctness-reviewer`, `diff-reviewer`, `fix-reviewer` (all read-only) |
| `HUNT-LIST.md` | The failure modes every reviewer checks (15 at most) |
| `hooks/` | `plan-guard`, `git-guard`, `secret-guard`, and `readonly-guard` (attached to every agent, so reviewers can't change what they review) |
| `settings.reference.json` | Sandbox, permissions and hook wiring |
| `CLAUDE.md` | The rules every session follows. It imports `~/.claude/CLAUDE.private.md` (not in this repo) for personal or employer-specific rules, so the repo stays organization-agnostic |
| `LESSONS.template.md` | Starting point for `~/.claude/LESSONS.md`, where reviews log what they taught the workflow. Install copies it once; the real file is private and never committed |
| `cloud/` | Setup scripts for Claude Code on the web |
| `test/` | Tests for the hooks |

## Install

```bash
bash install.sh           # dry run: shows what would change
bash install.sh --apply   # links everything into ~/.claude, backing up what it replaces
bash test/hooks.test.sh   # check the guards
```

To require an approved plan in a repo, add a `.plan-guard` file at its root.

Requires `jq`.

## Cloud environments

Claude Code on the web runs each session in a fresh Ubuntu sandbox that already has Ruby, Node and PostgreSQL. In the environment's setup script:

```bash
curl -fsSL https://raw.githubusercontent.com/NoorulainKhaliq/claude-skills/master/cloud/dotnet.sh | bash
```

PostgreSQL isn't kept running between sessions, so `cloud/postgres.sh` belongs in a project's SessionStart hook.
