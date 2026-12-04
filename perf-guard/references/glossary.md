# Performance glossary

Each entry: **definition**, *why it matters*, how to spot it, the usual fix.

## Time and frames

**Frame budget.** The time one frame may take: 16.7 ms at 60 Hz, 8.3 ms at 120 Hz. *Miss it and the frame drops.* Spot: frame time over budget in a profiler. Fix: move work off the frame path, do less per frame.

**Dropped frame / jank.** A refresh where no new frame was ready, so the previous one shows again. *Reads as stutter.* Spot: gaps between frame swaps of two or more refresh intervals. Fix: find the long task in that frame.

**Frame pacing.** How evenly frames arrive. *Even 30 fps feels smoother than 50 fps with jitter.* Spot: standard deviation of frame gaps. Fix: steady work per frame, present on vsync.

**Vsync.** The display's refresh tick; frames are shown on it. *Open-to-screen times are quantized to it.*

**Latency (input-to-photon).** Time from a click or key to the changed pixels on screen. *What "responsive" means.* Measure: timestamp the input, record the next frame swap.

**Sync cost / blocking time.** Time an action holds the main thread before returning. *Nothing else (input, animation) runs meanwhile.* Measure: timestamp before and after the call.

**Long task / stall.** Main-thread work over about 50 ms. *Felt as a freeze.* Fix: split, defer, or move to a worker.

**Throughput vs latency.** Work done per second versus time to the first result. *A batch job wants throughput; UI wants latency.* Thumbnails: newest-first for latency.

**Idle cost.** CPU, GPU and redraws when the user does nothing. *Battery and heat.* Target: 0 redraws, under 1 % CPU.

**Startup time (cold / warm).** Launch to first useful frame; cold = nothing cached. Fix: lazy-create rarely used parts, defer non-visible work.

## Threads and scheduling

**Main thread / GUI thread.** The thread that handles input, runs UI logic and bindings, and prepares frames. *Anything slow here freezes the app.*

**Render thread.** Draws the prepared scene (Qt Quick, browsers with compositor threads). *Can be busy while the main thread is idle, and the reverse.*

**Worker pool.** A bounded set of background threads for heavy tasks. *Parallel work without starving the UI.* Size it below the core count when playback or rendering also needs cores.

**Priority / newest-first (LIFO).** Run the most recent request first. *When scrolling, what is on screen now beats what scrolled away.*

**Cancellation.** Dropping queued or running work nobody needs any more. *Without it, scrolling fast leaves a backlog that burns CPU for seconds.*

**Debounce / throttle.** Debounce: run once after events stop. Throttle: run at most every N ms. *Turns a storm of events into a few runs.*

**Backpressure.** Producer slows down when the consumer is behind. *Prevents unbounded queues and memory growth.*

**Contention / lock wait.** Threads waiting on the same mutex. *Profiles show few samples on the waiting thread: it is blocked, not computing.*

## UI frameworks (declarative and reactive)

**Binding.** An expression the framework re-evaluates when something it read changes (QML bindings, computed properties, React render). *Cheap one at a time, expensive by thousands.*

**Dependency tracking.** The framework records what a binding read during its last evaluation and re-runs it only when those change. *A binding that skips a read when hidden (short-circuit) stops depending on it.*

**Binding cascade.** One change re-evaluates bindings that change other values that re-evaluate more bindings. *A scroll position fanning out through thousands of items.* Spot: deep stacks of binding updates in a sample. Fix: break the chain, quantize the source, gate on visibility.

**Broadcast signal / signal storm.** One generic "changed" event that wakes every listener. Fix: narrow signals, emit only on real change.

**Delegate / row / cell.** The UI instance made per item of a list or repeater. *Its creation cost times N is paid on every rebuild.*

**Virtualization / windowing.** Creating rows only for the visible range plus a margin. *Constant cost regardless of list length.*

**Culling.** Skipping work and drawing for items outside the viewport.

**Quantized bounds (hysteresis).** Visibility bounds that move in steps (for example 256 px) instead of every pixel. *Visibility bindings re-run once per step, not every scroll frame.*

**Reconciliation / keyed lists.** Matching old and new list entries by key so rows are reused. *Keying on a fresh array (or index with reorders) recreates every row.*

**Lazy creation / Loader.** Build a component on first use, not at startup. *Startup and memory drop; first open pays once.*

**Stale pattern.** A hidden panel marks itself stale instead of refreshing, and catches up when shown.

**Incubation.** Qt's object creation step; heavy in samples when delegates are being recreated.

**Layout / polish / reflow.** Computing sizes and positions. *Triggered by size changes; can cascade through parents.*

**Overdraw.** Pixels painted several times per frame by stacked layers. *GPU fill-rate cost; matters on large surfaces.*

**Offscreen layer / texture cache (layer.enabled, will-change).** Rendering an item into its own texture. *Saves work for static content, costs memory and redraws when content changes.*

## Algorithms and data

**Big-O.** How cost grows with input size n. O(1) constant, O(n) linear, O(n log n) sort, O(n^2) pairwise. *500 items: O(n^2) = 250,000 operations per event.*

**Hot path.** Code run very often (per frame, per mouse move, per edit). *Small costs there multiply.*

**Incremental update.** Change only what an event touched instead of recomputing everything.

**Sweep line.** Sort intervals, walk them once keeping an active set. *Turns per-point scans over all items into one pass.*

**Index / hash map.** Precomputed lookup (by id, track, time, path). *Replaces scanning.*

**Memoization.** Caching a pure function's result by its inputs.

**Allocation churn / GC pressure.** Many short-lived allocations causing garbage-collection pauses. Fix: reuse buffers, avoid per-frame object creation in JS.

## Memory

**RSS (resident set size).** Memory pages currently in RAM. *Includes shared libraries; rough.*

**Footprint (dirty memory).** Memory the process owns that the OS cannot simply drop. *The number Activity Monitor's Memory column and memory pressure care about.* macOS: `footprint PID`.

**Heap / malloc zones.** Where `new`/`malloc` memory lives; small vs large allocation classes. *Large blocks of identical size usually mean decoded frames or images.*

**Leak vs bloat.** Leak: unreachable memory never freed. Bloat: reachable but unnecessary (oversized caches). *Bloat is more common and shows as flat but high, or growing with use.*

**Cache budget / eviction.** Byte cap and the rule for dropping entries (LRU, farthest-from-current). *Unbounded caches are slow leaks.*

**Cache key.** What identifies an entry. *Path alone serves stale data when a file is replaced; use path + size + mtime.*

**Working set.** Memory actively needed for the current task. *Aim to keep footprint near it.*

**Memory pressure.** System running low; the OS compresses or swaps. Respond by dropping caches.

## Media and graphics

**Decode.** Turning compressed video/audio into raw frames/samples. *A 4K RGBA frame is about 33 MB; 1080p about 8 MB.*

**GOP / keyframe (I-frame).** Group of pictures starting at a self-contained keyframe; other frames depend on earlier ones. *Seeking to a frame decodes from the previous keyframe: up to GOP length frames (300 for a 10 s GOP at 30 fps).*

**Long-GOP.** Camera and phone codecs with keyframes seconds apart. *Exact-frame seeks are expensive.*

**Non-reference frames.** Frames no other frame depends on (most B-frames). *Can be skipped while seeking.*

**Frame threading / slice threading.** Codec parallelism. *Frame threading multiplies buffered frames (memory); background decoders use one thread.*

**Hardware decode.** GPU or media engine decoding. *Low CPU and power; limited sessions.*

**Proxy / preview render.** Lower-cost media or pre-rendered segments for smooth playback.

**Scrub cache.** Frames kept while stepping back and forth in a monitor. *Wrong for random-access users like thumbnails.*

**Texture upload.** Copying an image to the GPU. *Large or frequent uploads cost frame time.*

## Measurement

**Profiler / sampler.** Tool that records stacks periodically (`sample`, `perf`, Instruments, Chrome Performance). *Shows where time goes; count, don't guess.*

**Heaviest stack / top of stack.** The call path with most samples; the leaf functions consuming CPU.

**Instrumentation.** Temporary timers or logs around suspects. *Remove before commit.*

**Baseline.** The same measurement on the code before the change. *Every claim compares to it.*

**Repro script.** An automated sequence that performs the slow action on realistic data. *Turns "feels slow" into a number.*

**Flaky test.** Passes or fails depending on timing or environment. *Rerun serially before calling a regression.*

**p50 / p90 / p99.** Median and tail percentiles. *Users feel the tail.*
