# Native, C++, Swift, Rust, games, media pipelines

## Data structures and algorithms

- Index what you look up: hash by id, maps by (track, time), sorted vectors for ranges. A scan inside an event handler is a bug at scale.
- Interval problems (what covers time t, overlaps, render bars): sort by start, sweep with an active set.
- Pairwise problems (duplicates, collisions): bucket first (by path, grid cell), compute per-item values once, compare cheap values.
- Incremental derived state: recompute only items an edit touched and their neighbours; keep a dirty set.
- Copy-on-write snapshots for undo are fine, but diffing them per edit must be cheap (compare by id and version, not deep equality of variant maps).

## Threads

- UI thread coordinates; work goes to a bounded pool with priorities and cancellation tokens checked between steps.
- Newest-first for user-visible requests (thumbnails, previews); drop requests whose view went away.
- Avoid locks on the UI thread; hand results back with a queued message. If a sample shows the UI thread waiting, find the lock or I/O.
- Size worker pools below the core count when playback/rendering needs cores; background codecs single-threaded.

## Memory

- Every cache: key (content identity), byte budget, eviction policy, owner. Check the access pattern matches the cache design.
- Pool large buffers (frames, images) instead of allocating per use.
- Watch identical large allocation sizes in heap summaries: they are frames or images somebody is holding.
- React to memory pressure by dropping caches.

## Media

- Seek: decode from the previous keyframe; while scrubbing show the nearest keyframe, decode exact once the scrub rests.
- Skip non-reference frames when decoding far ahead.
- Decode at display size where the codec allows; convert colour on the GPU.
- Prefer hardware decode for playback; software, single-threaded, for background stills.
- Thumbnails: keyframe-only, small, cached by (path, size, mtime, time bucket), only for visible items.
- Audio: real-time thread never allocates, locks or does I/O.

## Games / real-time loops

- Fixed budget per frame split across update, physics, render; measure each.
- No allocation in the frame loop; object pools.
- Spatial partitioning for collisions and culling.
- Sleep when the window is hidden or unfocused; cap frame rate to the display.

## Profiling tools

- macOS: `sample PID 5` (stacks), Instruments Time Profiler / Allocations / Leaks, `footprint PID`, `heap -s PID`, `MallocStackLogging=1` + `malloc_history PID -allBySize`, `vmmap -summary PID`.
- Linux: `perf record -g -p PID` + `perf report`, `heaptrack`, `valgrind --tool=massif`, `/proc/PID/status` (VmRSS).
- Windows: Windows Performance Recorder/Analyzer, Visual Studio Diagnostic Tools.
- Rust: `cargo flamegraph`, `dhat`. Swift: Instruments, `os_signpost` intervals.
