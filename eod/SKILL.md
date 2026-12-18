---
name: eod
description: My end-of-day update from what I actually did today, in my "-" line format. Use for "eod", "end of day", "what did I do today".
---

# eod

Write today's update from evidence, ready to paste.

## Gather

"Today" means the local date, unless I name another day.

- **Azure**: items I changed today (state, comment, work logged). Use `query_wiql` with `[System.ChangedBy] = @Me`, then check the history so bot edits don't count.
- **Git**: `git log --all --since=midnight --author="$(git config user.email)"` in the current repo and any sibling repos with commits today.
- **PRs**: ones I opened, updated, reviewed or merged today.
- **Meetings**: today's meetings, if a meetings tool is available.
- Anything I add in the prompt.

## Write

- One line per piece of work, not per commit. Group commits and PRs under their work item.
- Bug: `-[Bug 61697](url): <work item title>`
- Anything else: `-<what got done>`, sentence case, no period.
- Meeting: `-Discussion with <who> on <topic>`
- Order: bugs, features, reviews, meetings.
- Never invent work. If the day looks thin, ask me what to add.

## Output

Only the lines:

```
-[Bug 61697](url): Chats by Hour Chart Displays Only 13 Hours Instead of 24
-Agent new design implementation
-Discussion with AITC on new staging workflow and implementation
-Implementation of reviews and rating on AI quality API flows
```

Take the URL from the work item's `_links.html.href`.
