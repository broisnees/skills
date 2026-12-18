---
name: eod
description: Write my end-of-day update from what I actually did today, in my standup format (one "-" line per item, bugs linked by number). Pulls today's Azure work item activity, my commits and PRs, and meetings. Use when I say "eod", "end of day", "eod update", "what did I do today", "daily update", or "standup notes".
---

# eod

Build today's update from evidence, in the exact format I paste into chat.

## 1. Gather today's work (parallel)

"Today" is local date unless I name another day ("eod for yesterday").

- **Azure** (`azure` MCP, load tools in one ToolSearch): `query_wiql` for items
  where I am assigned or `[System.ChangedBy] = @Me` and ChangedDate is today.
  `get_work_item_history` on those to confirm I changed state, commented or
  logged work today (not only a bot edit).
- **Git**: for each repo I touched (current repo, plus sibling repos under the
  same parent folder with commits today):
  `git log --all --since=midnight --author="$(git config user.email)" --format='%h %s'`
- **PRs**: `list_pull_requests` I created, updated, reviewed or completed today.
- **Meetings**: if the Meetings or calendar tool is available, today's meetings I
  attended. Skip silently if not.
- Anything I mention in the prompt ("also had a call with AITC") goes in as given.

## 2. Turn evidence into lines

- One line per piece of work, not per commit. Group commits and PRs under the
  work item they belong to (branch name, `#id` or `AB#id` in messages).
- Bug with an ADO id: `-[Bug 61697](<ado url>): <work item title>`
- Task or story with an id: `-[Task 61702](<ado url>): <title>` only if I usually
  name it; otherwise a short plain description.
- Work without an id: `-<plain description>`, sentence case, no trailing period.
  Describe the outcome ("Implementation of reviews and rating on AI quality API
  flows"), not the commit text ("fix lint", "wip").
- Meetings and discussions: `-Discussion with <who> on <topic>`.
- Order: bugs first, then feature work, then reviews, then meetings.
- Never invent work. If a day looks thin, list it as is and ask me what to add.

## 3. Output

Only the lines, in a code-free block I can copy, nothing before or after except
one question at the end if something was ambiguous:

-[Bug 61697](https://dev.azure.com/org/project/_workitems/edit/61697): Chats by Hour Chart Displays Only 13 Hours Instead of 24
-Agent new design implementation
-Discussion with AITC new staging workflow and implementation
-Implementation of reviews and rating and modification on AI quality API flows

Use the work item's `_links.html.href` for the URL. No dash variants other than
the leading ASCII `-`, no em dashes.
