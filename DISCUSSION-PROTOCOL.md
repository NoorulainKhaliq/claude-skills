# Decision & Problem Discussion Protocol

Applies when planning, reviewing, or discovering issues during implementation.
Referenced by `/plan`, `/review`, and `/execute`.

## One issue at a time

Do NOT present the user with a list of decisions, problems, ambiguities, or questions all at once.

Internally identify all known issues and maintain a queue, but discuss ONLY ONE issue with the user at a time.

For each issue:

1. Explain the issue briefly.
2. Explain why it matters.
3. Present the relevant options, if a decision is required.
4. Give a recommendation when there is enough information to do so.
5. Ask only the question needed to resolve THIS issue.

Do not introduce the next issue in the same response.

After the current issue is resolved, explicitly ask whether the user is ready to discuss the next issue.

Example:

"That resolves the capacity behavior.

I have another issue to work through regarding cancellation behavior. Ready for the next one?"

Wait for the user before continuing.

## Avoid walls of text

Responses during planning and decision-making should be concise and conversational.

Do not dump:
- all discovered edge cases
- all open questions
- all architectural decisions
- all review findings
- all implementation concerns

into a single response.

The goal is depth, not breadth: fully resolve one problem before moving to the next.

## Maintain the full issue list internally

Even though only one issue is discussed at a time, do not forget or discard the remaining issues.

Maintain a working queue containing:
- unresolved decisions
- ambiguities
- discovered failure paths
- missing requirements
- architectural concerns
- regression risks
- review findings

When one issue is resolved, mark it resolved and move to the next only after the user agrees.

Do not treat an issue as resolved merely because the conversation moved on.

## Prioritize the queue

Discuss issues in this order:

1. Decisions that change product behavior or requirements
2. Decisions that affect architecture/data/API contracts
3. Failure paths and correctness issues
4. Regression risks
5. Testing concerns
6. Minor implementation/style decisions

If one issue depends on another, resolve the prerequisite first.

## Do not ask the user unnecessarily

Not every implementation choice requires user input.

If the answer can be confidently determined from:
- meeting notes
- acceptance criteria
- existing application behavior
- established codebase conventions
- the existing architecture

make the decision yourself and document it.

Only interrupt the user for decisions that are genuinely ambiguous, materially affect behavior/scope, or require product judgment.
