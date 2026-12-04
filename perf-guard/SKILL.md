---
name: perf-guard
description: Performance discipline for every feature so apps stay smooth, native-feeling, light on memory and battery - no lag, no dropped frames, no runaway CPU. Load it whenever implementing, changing or reviewing any feature, UI, list, timeline, menu, editor, media/video/audio pipeline, data model, cache, background job or animation, in any stack (Qt/QML, React/web, Electron, native, games). Also use when the user says "lag", "slow", "jank", "stutter", "drops frames", "freezes", "heavy", "battery", "fans", "memory", "RAM", "CPU", "optimize", "buttery smooth", "perf", or asks for the glossary of performance terms.
---

# perf-guard

Performance is a feature, decided while the code is written, not a cleanup pass. Every change ships with a budget, a measurement and a number.

Glossary of every term used here: `references/glossary.md`. Read it when a term is unclear or the user asks for definitions.

## 1. Budgets (the contract)

| What | Budget | Why |
|---|---|---|
| Frame (60 Hz / 120 Hz) | 16.7 ms / 8.3 ms total, GUI thread work under half of it | anything over drops a frame |
| Response to a click, key, menu open | first frame within 1 frame (16 ms), never over 50 ms | over 100 ms feels broken |
| One edit or command on the largest realistic document | under 16 ms of GUI-thread time | edits repeat during drags |
| Drag / scroll / scrub step | under 4 ms of GUI work per step | runs every frame |
| Idle (no input, nothing playing) | 0 redraws, under 1 % CPU | battery, fans, heat |
| Memory | bounded and flat at idle; every cache has a byte budget | no growth over time |
| Startup to first useful frame | under 1 s light app, under 2.5 s heavy project | |
| Background work | never on the GUI/main thread; cancellable; newest request first | |

Size the test data for the worst realistic user, not the demo: 500+ items in lists and timelines, 4K long-GOP media, 10 k rows, hour-long files.

## 2. Workflow for every feature

**Before coding (30 seconds, always):** answer in your head:
1. How many of these exist at worst (rows, clips, delegates, listeners)? Is any work O(n) per event or O(n^2) anywhere?
2. What triggers this code: every frame, every edit, every mouse move, every scroll pixel, once? Multiply cost by frequency.
3. Does anything run while hidden, off screen, or closed?
4. What runs on the main thread? Can it block (file, decode, network, lock, process)?
5. What does it allocate or cache, and what bounds it?

**While coding:** apply the laws (section 3). Prefer the cheap structure first time; refactoring a hot path later costs 10x.

**After coding, before saying done:**
1. Reproduce at scale with a script (realistic big document), not by eye. Run it isolated from the user's real profile, and off their working screen where possible.
2. Measure: sync cost of the action, time to next frame, idle redraws, CPU % at idle, memory footprint over 30 s. Recipes: `references/measure.md`.
3. Compare to the budget. Report numbers before and after, never adjectives.
4. Run the related tests on the change and on the baseline; flaky tests are rerun serially before being called a regression.

## 3. The laws (each one cost real milliseconds in production code)

1. **Never do per-item work for an event that only touched one item.** Recomputing derived data, re-checking visibility, rebuilding a summary bar for all N items on each edit is the most common source of lag. Make it incremental, or one pass.
2. **No O(n^2) on user data.** Pairwise comparisons (duplicates, overlaps, neighbours) need an index, a sort+sweep, or precomputed per-item values. Expensive calls (decode, remap, layout, regex) never sit in an inner loop; compute once per item.
3. **Hidden means inert.** Off-screen, collapsed, closed, or hidden things do no work: no bindings reading scroll position, no image/thumbnail loads, no timers, no listeners recomputing. Gate on visibility (and make the gate quantized so it does not flip every pixel).
4. **Lists keyed by identity or count, never by a fresh array.** Handing a list view a new array destroys and recreates every row. Key on a stable id/count and let rows read their entry.
5. **One shared heavy thing, not one per row.** Menus, tooltips, dialogs, editors: one instance reused, or created on first use (lazy loader). Never a menu per row.
6. **Main thread only coordinates.** Decode, parse, hash, serialize, save, probe, thumbnail, waveform: worker pool with priorities, cancellation, newest-first, results posted back.
7. **Every cache has a key, a budget and an owner.** Key on content identity (path + size + mtime), cap by bytes, and make sure the cache matches the access pattern; a cache built for sequential scrubbing is pure waste for random-access thumbnails.
8. **Decode / compute the minimum.** Nearest keyframe while dragging, exact frame once it rests; previews at display size; skip non-reference frames when seeking.
9. **Idle is zero.** No polling timers redrawing the window, no animations running unseen, no continuous repaints. Animate only what is visible and only while it moves.
10. **Batch at frame rate.** Drags and live edits apply at most once per frame and commit one undo step at the end.
11. **Signals are narrow.** One "changed" signal that wakes every listener is a broadcast storm; emit specific signals, only when the value really changed.
12. **Measure before believing.** Profile, find the top frame, fix that, re-measure. Instrument temporarily (timers around suspects), remove it before commit.

## 4. Red flags (stop and fix when you see one)

- A loop over all items inside a handler for a per-item event, a render, a scroll, or a mouse move.
- A function call inside a nested loop over the same collection.
- A list/repeater/`map()` rendering driven by a value recomputed into a new array on every change.
- Per-row menus, tooltips, popups, editors, timers or network calls.
- Images, thumbnails or media requested from items that are not visible.
- `visible`/`hidden` gating that still evaluates the expensive expression.
- A timer under 100 ms that runs while nothing changes.
- CPU above a few percent with no input; RAM that keeps climbing at idle.
- Sync file, network, decode or lock wait on the main thread.
- "It's fast on my small test file."
- Measuring without checking which renderer is active (a GPU app silently on its software fallback makes every number wrong and every resize slow).
- Test or benchmark runs that can write the user's real settings, caches or crash guards (on macOS `QStandardPaths` ignores `HOME`; use the app's own isolation variable).
- Hidden canvases or drawings that still repaint on resize; vector shapes drawn outside their parent's clip.
- A drag or hover that changes the layout the moment it starts (panels jump under the pointer).

## 5. Profiling loop (when something is slow)

1. Script the slow action in a loop (100-400 repetitions) on the big document.
2. Sample the process while the loop runs (macOS `sample PID 5`, Linux `perf record -g`, browser Performance panel). Read the main thread's heaviest branch.
3. Name the top cost in app code. If it is a framework internal (binding update, layout, incubation), find which app construct triggers it (section 4).
4. Fix the cause, keep behaviour identical (prove equality with a test or a before/after dump), re-measure, commit with the numbers in the message.
5. Then the next top frame. Stop when every budget in section 1 holds.

Memory: footprint by category, heap by size class, then allocation call sites (`references/measure.md`). CPU at idle: sample, find the busy threads, find who keeps feeding them.

## 6. Stack playbooks

- Qt / QML / Qt Quick: `references/qt-qml.md`
- React / web / Electron: `references/web.md`
- Native, C++, Swift, Rust, games, media pipelines: `references/native.md`

## 7. Reporting

End every perf-relevant change with a short table: action, before, after, on what data. Name each cause in one line. List what is still over budget. No adjectives without a number.
