---
name: upme
description: Show my Azure DevOps work in priority order. Pulls my active bugs, tasks and stories, the current sprint, PRs waiting on my review, and failing builds, then says what to work on first. Use when I say "upme", "what's up for me", "what should I work on", "my tasks", "my bugs", "what's my priority", or "what's on my plate".
---

# upme

Answer one question fast: **what do I work on right now, and what comes after.**

Uses the `azure` MCP tools (see `azure-board-mcp` for the tool map). Load them
in one ToolSearch call. No active project: `switch_project` with no args. 401:
`auth_status`, then tell me to re-auth. Never guess data.

## 1. Gather (parallel calls)

- `list_work_items` mine=true, states not Closed/Done/Removed/Resolved.
- `list_work_items` sprint=true and `get_sprint` for the sprint dates and days left.
- `query_wiql` for bugs assigned to me with Priority and Severity, plus anything
  changed by someone else in the last 2 days (new comments, reassigned to me,
  reopened).
- `list_pull_requests` where I am a reviewer and have not voted, and my own open
  PRs (comments to answer, rejected votes, merge conflicts).
- `list_builds` failures on branches I own or PRs I opened.

## 2. Rank

Score each item, highest first:

1. Production or Severity 1-2 bugs, anything tagged hotfix/blocker/urgent.
2. Reopened items and items a teammate is blocked on (PR review requested,
   linked item waiting on mine).
3. Priority 1 work in the current sprint, nearer target date first.
4. My PRs with requested changes or failing CI (cheap to unblock).
5. Remaining sprint work by Priority, then by age.
6. Backlog items assigned to me but outside the sprint.

Already In Progress beats New at equal rank: finish before starting.

## 3. Output

Keep it scannable in 15 seconds. Link every id to its ADO URL.

```
Sprint 42 · 4 days left · 6 open · 2 bugs

Do now
1. [Bug 61697](url) Chats by Hour shows 13 hours, P1 Sev2, Active. Why: sprint P1, reopened yesterday.

Next
2. [PR 1234](url) review for Ram, waiting 2 days.
3. [Task 61702](url) ...

Waiting / blocked
- [Task 61650](url) blocked on API from backend team.

Heads up
- Build failing on feature/reviews-rating (test step).
- New comment on Bug 61697 from QA.
```

End with one line: the single thing I should start, and offer to move it to
Active or open its branch. Change work item state only when I say so.
