# claude-skills

Personal Claude Code skills (slash commands) and subagents. This repo is the source
of truth; the files are symlinked into `~/.claude/` so Claude Code picks them up.

## Layout

```
.
├── agents/        # custom subagents (one markdown file each)
│   ├── pr-reviewer.md
│   └── shortcut-story-drafter.md
├── execute/       # /execute
├── plan/          # /plan
├── prep/          # /prep
├── review/        # /review
├── pr/            # /pr
├── ship/          # /ship
├── story/         # /story  (wraps the shortcut-story-drafter agent)
└── gsd/           # the get-shit-done command suite
```

Each skill folder holds a `SKILL.md`. Agents are single markdown files with YAML
frontmatter (`name`, `description`, `tools`) and a system prompt body.

## How it's wired

Claude Code reads skills from `~/.claude/commands` and agents from `~/.claude/agents`.
Both are symlinked back to this repo so edits here are picked up live and stay versioned:

```bash
# commands directory points at this repo
ln -s "$PWD" ~/.claude/commands

# individual agent symlinked into the agents directory
ln -s "$PWD/agents/pr-reviewer.md" ~/.claude/agents/pr-reviewer.md
```

## Core workflow

A change moves through these skills in order:

1. **`/review`** — self-review the diff, run the linter, run the full test suite.
   Everything must pass before moving on. The code-review step is delegated to the
   `pr-reviewer` agent.
2. **`/pr`** — create story-telling commits and draft a PR description (no push).
3. **`/ship`** — push the branch and open the PR.

## pr-reviewer agent

Reviews code for correctness, edge cases, security, and consistency, then returns a
structured report with findings graded blocking / should-fix / nit and an overall
verdict.

- Pass a **GitHub PR number or URL** → it pulls the diff with `gh` and reviews that PR.
- Pass **nothing** → it reviews the current local branch diff against the base branch.
- It only posts comments to GitHub when explicitly asked.

Invoke it directly, or let `/review` call it as part of the pre-PR checks.

## shortcut-story-drafter agent

Turns a conversation, bug analysis, or code diff into a well-formed Shortcut story —
title, type, structured description, acceptance criteria, and placement in the right
epic/team via the Shortcut MCP.

- **Drafts by default** — returns the full story for review without touching Shortcut.
- Only **creates** the story when explicitly told to file it, and searches for
  duplicates first.

## Setup on a new machine

```bash
git clone https://github.com/NoorulainKhaliq/claude-skills.git ~/Desktop/skills
ln -s ~/Desktop/skills ~/.claude/commands
ln -s ~/Desktop/skills/agents/pr-reviewer.md ~/.claude/agents/pr-reviewer.md
```
