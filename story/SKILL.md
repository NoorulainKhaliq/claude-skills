# Story

Draft (and optionally file) a Shortcut story from the current context — a conversation,
a bug analysis, or a code diff.

## Steps

### 1 — Delegate to the shortcut-story-drafter agent

Invoke the **`shortcut-story-drafter`** subagent via the Agent tool. Hand it:

- Whatever the user described after `/story` as the subject of the story.
- Relevant context already in the conversation (bug analysis, decisions, file/diff
  references). If a diff or files are mentioned, let the agent read them.

The agent **drafts by default** — it returns a full story (title, type, structured
description, acceptance criteria, resolved epic/team/labels) without touching Shortcut.

### 2 — Present the draft

Show the agent's draft to the user. Do **not** create the story yet.

### 3 — File on confirmation

Only when the user says to create/file/open it, tell the agent to create the story
(it searches for duplicates first), then report the new story URL and ID.
