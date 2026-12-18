---
name: upme
description: My Azure DevOps work ranked by priority, with the one thing to start now. Use for "upme", "what should I work on", "my tasks", "my bugs".
---

# upme

Tell me what to work on now and what comes next.

## Gather

Use the `azure` MCP tools. If no project is set, call `switch_project`. On a 401, call `auth_status`.

- My open work items (bugs, tasks, stories) with state, priority, severity and sprint.
- Current sprint and days left.
- PRs waiting on my review, and my own PRs with comments or failing CI.
- Items someone else changed in the last 2 days (reassigned, reopened, new comment).

## Rank

1. Sev 1-2 bugs, blockers, hotfixes.
2. Reopened items and anything a teammate is waiting on.
3. Sprint P1, nearest target date first.
4. My PRs that need a fix.
5. Remaining sprint work by priority.
6. Backlog.

At equal rank, finish In Progress before starting New.

## Output

```
Sprint 42 · 4 days left

Do now
1. [Bug 61697](url) Chats by Hour shows 13 hours (P1, reopened)

Next
2. [PR 1234](url) review for Ram, waiting 2 days
3. [Task 61702](url) Agent new design

Blocked
- [Task 61650](url) waiting on backend API
```

End with one line naming what to start. Change work item state only when I ask.
