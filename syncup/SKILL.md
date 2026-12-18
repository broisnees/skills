---
name: syncup
description: Get my repo back in sync and show where my PRs stand. Checks dirty and unpushed work, branch drift from the default branch, stale merged branches, my open PRs, and teammates' PRs touching my area, then asks before committing, rebasing or pushing. Use when I say "syncup", "sync up", "catch me up on the repo", "sync my branch", "am I up to date", or "where are my PRs".
---

# syncup

Get me back into flow on a repo with minimal thinking: what's dirty, what's
behind, what's open, and fix it with my OK.

## 1. Read the state (no changes yet)

Run in the repo root:

- `git fetch --all --prune`
- `git status --porcelain=v2 --branch`: branch, upstream, ahead/behind, dirty files.
- Default branch: `git symbolic-ref refs/remotes/origin/HEAD`.
- Drift: `git rev-list --left-right --count origin/<default>...HEAD`.
- `git stash list`, unpushed local branches
  (`git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads`),
  local branches already merged into default.
- Remote host from `git remote get-url origin`:
  - Azure (`dev.azure.com` / `visualstudio.com`): `azure` MCP
    `list_pull_requests` for my PRs and PRs where I am reviewer.
  - GitHub: `gh pr list --author @me` and `gh pr list --search "review-requested:@me"`.
- For my PR branches: CI status, review votes, unresolved comments, merge conflicts.
- Teammates' open or recently merged PRs that touch the same files as my branch
  (conflict risk).

## 2. Report (15-second scan)

```
repo · branch feature/x → main
Local: 3 files dirty, 2 commits unpushed, 14 behind main
Stash: 1 (2 days old)
My PRs: !812 reviews-rating, 1 approval, CI green, 2 comments open
Review for me: !815 by Sita (3 days)
Overlap: !809 by Hari merged auth/session.ts, which I also changed
Stale: 4 local branches already merged
```

## 3. Fix, asking first

Ask with AskUserQuestion, one batch, recommendation first, for each decision
the state needs:

- **Dirty files**: commit (I write the message, imperative subject, no AI
  trailer), stash, or leave.
- **Behind default**: rebase (default) or merge. Before rebasing, check for
  conceptual conflicts in files changed upstream. Resolve conflicts with me, never
  by picking a side blindly.
- **Unpushed / rebased**: push. After a rebase use
  `git push --force-with-lease=<branch>:<pre-rebase sha>`, never plain `--force`.
- **Stale merged branches**: delete locally (`git branch -d`, never `-D` unasked).
- **PR comments**: offer to address them now.

Then run what I picked, run the focused tests or build for touched code after a
rebase, and print the final one-line state.

## Never

- Discard my changes (`reset --hard`, `checkout -- .`, `clean -f`) without an
  explicit yes for that exact command.
- Push to the default branch directly, merge or close a teammate's PR, or vote
  on PRs unasked.
