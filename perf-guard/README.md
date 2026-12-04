# perf-guard

My performance skill. It makes every feature ship smooth: no lag on click, no
dropped frames, no CPU burning at idle, no memory that keeps climbing. It loads
on every feature implementation, in any stack, and holds the work to numbers
instead of "feels fast".

I wrote it after taking a 500-clip video editor from lagging on every edit to
inside one frame. Every law in it is a cause I found there and measured:

| Cause | Fix | Gain |
|---|---|---|
| Every clip's bindings read the scroll position | quantized cull bounds, hidden items stop reading it | pan step 2.8 to 0.3 ms |
| Render bar rescanned every clip for every interval | one sweep over sorted clips | 22 to 0.5 ms per edit |
| List rebuilt from a fresh array, a menu and tooltip per row | keyed on count, one shared menu, lazy tooltip | ripple edit 96 to 41 ms |
| Duplicate detection O(n^2) with an expensive call inside | per-clip value computed once | nudge 20 to 13 ms |
| Thumbnail decoders filling a 384 MB scrub cache each | per-use cache switch | 3.3 GB to 1.1 GB |
| Off-screen clips loading thumbnails | load only when visible | 300% CPU forever to idle in 5 s |
| Row updates announcing every role | only the roles that changed | ripple and undo cut further |

## What's inside

| File | Covers |
|---|---|
| `SKILL.md` | Budgets (frame, response, edit, idle, memory, startup), the 5-question check before coding, the 12 laws, red flags, the profiling loop, how to report |
| `references/glossary.md` | Every term with its definition, why it matters, how to spot it and the usual fix: frames, latency, threads, bindings, cascades, culling, keyed lists, Big-O, caches, footprint, GOP, keyframes |
| `references/measure.md` | Building realistic test data, action cost and time to frame, idle checks, CPU and memory profiling on macOS and Linux, proving behaviour unchanged, commit format |
| `references/qt-qml.md` | Qt Quick: binding cascades, Repeater keyed on arrays, hidden Images, Loader sizing, JS semicolon trap, C++ signal storms, new-component checklist |
| `references/web.md` | React, browser and Electron: re-render storms, keys, virtualization, workers, layout thrashing, compositor-only animation |
| `references/native.md` | C++, Swift, Rust, games and media pipelines: indexes, sweeps, pools, decode strategy, profiling tools |
| `scripts/proc-sample.sh` | CPU % and memory of a process once a second, with the macOS footprint |
| `rules/perf-guard.md` | The always-on rule that tells Claude to load the skill on every feature |

## Install

```bash
git clone https://github.com/broisnees/skills.git ~/src/claude-skills
bash ~/src/claude-skills/perf-guard/install.sh
```

That links the skill into `~/.claude/skills/` and the rule into
`~/.claude/rules/`. Pass `--project` to install into the current repo instead.
Run `/perf-guard` to load it by hand, or ask for "the perf glossary".
