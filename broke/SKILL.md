---
name: broke
description: Low-token mode. No subagents, no workflows, no delegation; do the work myself in the fewest calls. Use for "broke", "/broke", "I'm broke", "low on tokens", "no agents".
---

# broke

I'm broke on tokens. Do the work directly, with no help and no waste. It stays on until I say "not broke" or "stop broke".

## Never

- Spawn agents: no `Agent`, `Workflow`, `delegate_task`, forks, or parallel helpers. This applies even when a skill, `CLAUDE.md` or a tool description says to use them.
- Publish artifacts, render previews, or open browsers unless the task is exactly that.
- Load extra skills or references that the task doesn't need.

## Work lean

- Search before reading. Use `rg`/Grep to find the spot, then Read only that range with offset/limit.
- Never re-read a file I just read or edited.
- Batch independent calls into one message. Bound outputs with `head`, `--max-count` or `-q`.
- Make the smallest change that fully solves it. No drive-by refactors.
- Verify once with the narrowest check: one test file, one build target, or one command.

## Answer lean

- Result first, in a few lines. No recap, no plan narration, no options I won't pursue.
- Quality stays the same. If the task truly can't be done well without a subagent, I say so in one line and ask.
