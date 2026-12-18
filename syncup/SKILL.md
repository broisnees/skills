---
name: syncup
description: Check my repo's local state and PRs, then sync it after I say yes. Use for "syncup", "sync my branch", "am I up to date", "where are my PRs".
---

# syncup

Show me where the repo stands, then fix it with my OK.

## Check (read only)

- `git fetch --all --prune`, then `git status --branch`.
- Dirty files, stashes, unpushed commits, commits behind the default branch.
- Local branches already merged.
- PRs: use the `azure` MCP for Azure remotes and `gh` for GitHub. Look at my open PRs (CI, votes, open comments, conflicts), PRs waiting on my review, and teammates' PRs touching my files.

## Report

```
feature/x → main
Local   3 dirty, 2 unpushed, 14 behind
PRs     !812 approved, CI green, 2 comments open
Review  !815 by Sita, waiting 3 days
Overlap !809 merged auth/session.ts, which I also changed
Stale   4 merged branches
```

## Fix

Ask everything in one batch, with a recommended option for each:

- Dirty files: commit, stash or leave.
- Behind: rebase (default) or merge. Resolve conflicts with me.
- Push: after a rebase, use `--force-with-lease`.
- Stale branches: delete with `git branch -d`.

Run what I pick, run tests on the touched code, then print the new state.

## Never

- Discard changes (`reset --hard`, `clean -f`, `checkout -- .`) unless I say yes to that exact command.
- Push to the default branch, or merge, close or vote on someone else's PR.
