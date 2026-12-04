# Measurement recipes

Numbers before and after every change, on realistic big data, against a baseline build of the same code without the change.

## 1. Build realistic data first

- Lists/timelines: 500-1,000 items; documents: 10 k rows; media: 4K with long GOP (`ffmpeg -f lavfi -i testsrc2=s=3840x2160:r=30:d=20 -c:v libx264 -preset ultrafast -g 300 k4.mp4`), plus 1080p.
- Generate project files by script so every run starts identical.

## 1b. Isolate and verify the environment

- Point every scripted run at a throwaway profile (the app's own home/config override; on macOS `HOME` alone is not enough). Check afterwards that the user's real settings files did not change (`stat` their mtime).
- Confirm the renderer before trusting frame numbers (GPU, not a software fallback).
- Prefer offscreen runs for logic and counts; use the real window only for frame timing, and warn the user before windows appear on their screen.

## 2. Action cost (sync and to-frame)

In the app's script/console:
```
const t = Date.now(); action(); const sync = Date.now() - t;   // main-thread blocking
// then record the next frame-swap/rAF timestamp minus t: time to screen
```
Repeat each action twice (first run pays caches, second is steady state). Budgets: sync under 16 ms for edits, to-frame within one frame.

Loop form for profiling: run the action 100-400 times in one script step and attach a sampler during the loop.

## 3. Idle check

- Count frame swaps for 5 s with no input (pointer off the window). Expect 0.
- CPU per second for 30-40 s after opening the heaviest document: `scripts/proc-sample.sh PID 40`. Expect it to fall under 1 % within seconds. A plateau at N x 100 % means N threads busy: sample them.

## 4. Where CPU goes (macOS)

```
sample PID 5 -file out.sample
```
Find the `Main Thread` (or `com.apple.main-thread`) block; walk the heaviest branch to the first app frame. For idle CPU, list threads whose samples are not in wait functions (`__psynch_cvwait`, `mach_msg2_trap`, `__workq_kernreturn`, `poll`, `kevent`).
Linux: `perf record -g -p PID -- sleep 5; perf report --no-children`.

## 5. Where memory goes (macOS)

```
footprint PID                         # dirty memory by category (the honest number)
vmmap -summary PID                    # regions
heap -s PID                           # by size class and C++ class
MallocStackLogging=1 app ...          # launch with stack logging
malloc_history PID -allBySize > mh.txt   # call sites of live allocations
```
Aggregate `mh.txt` by the deepest app frame and sum bytes; repeated identical big sizes are frames/images (4K RGBA 33 MB, 1080p 8 MB, plane pools 512 KB-2 MB).

## 6. Prove behaviour is unchanged

- Unit test: old function vs new at every input (for example `costs(points)[i] == cost(points[i])` for every frame).
- Dump test: print the derived output for every item on both builds and `cmp` the dumps.
- Run the related UI/integration tests on both builds; rerun differences serially (parallel runs are flaky).

## 7. Commit message format

```
<what changed, one line>

<cause in two or three sentences>

<data set>: <action> <before> -> <after>, ...
```
