# React / web / Electron playbook

The same laws, in browser terms.

## Rendering

- **Re-render storms.** A context or store value that changes on every keystroke, scroll or tick re-renders every consumer. Split contexts, use selectors (`useSyncExternalStore`, Zustand/Redux selectors), keep fast-changing values out of broad context.
- **Fresh arrays and objects as props.** `items={list.filter(...)}` or inline `{}`/`() =>` defeat memoization every render. Memoize derived data (`useMemo`) on real inputs; stable callbacks (`useCallback`) where children are memoized.
- **Keys.** Stable ids, never array index for lists that reorder or insert. Wrong keys remount rows and lose state.
- **Long lists.** Virtualize (TanStack Virtual, react-window) beyond about 100 rows. Constant cost regardless of length.
- **Per-row heavy components.** One shared menu/popover/tooltip rendered once and positioned to the active row; not one per row.
- **Hidden still mounted.** Tabs and modals that stay mounted keep effects, subscriptions and intervals running. Unmount, or pause work while hidden (`document.visibilityState`, IntersectionObserver).

## Main thread

- Budget 16 ms per frame; a long task is over 50 ms (shown in the Performance panel).
- Heavy work (parsing, diffing, image processing, search indexing) in a Web Worker; transfer ArrayBuffers instead of copying.
- Break unavoidable main-thread work into chunks (`scheduler.yield()`, `requestIdleCallback`, `setTimeout(0)` batches).
- Batch DOM writes; never interleave reads (`offsetWidth`, `getBoundingClientRect`) and writes in a loop (layout thrashing).
- Input: `pointermove`/`scroll`/`resize` handlers do almost nothing; schedule real work with `requestAnimationFrame`.

## Animation and paint

- Animate `transform` and `opacity` only (compositor); avoid animating `width`, `height`, `top`, `left`, `box-shadow`, `filter` on large areas.
- `will-change` sparingly; each layer costs memory.
- Pause animations and canvases when off screen or the tab is hidden.
- Canvas/WebGL: redraw only dirty regions or on change, not in an unconditional rAF loop.

## Network and data

- Never fetch in a render loop or per row; batch and cache (React Query/SWR) with keys.
- Debounce search inputs; cancel stale requests (`AbortController`).
- Images: correct `srcset`/sizes, `loading="lazy"`, decode off main thread (`img.decode()`), never load full-size images for thumbnails.

## Memory

- Remove listeners, observers, intervals on unmount.
- Bounded caches (LRU with a size), revoke object URLs, close ImageBitmaps.
- Heap snapshots: compare two snapshots after repeating an action; growth that never drops is a leak.

## Electron

- Keep the main process free: heavy work in utility processes or workers.
- `contextIsolation` with narrow IPC; avoid sync IPC (`sendSync`) entirely.
- Defer creating hidden windows; throttle background windows (`backgroundThrottling`).

## Measuring

- Chrome Performance panel: record the action, read Main thread long tasks and their bottom-up callers.
- React Profiler: commits per action and why each component rendered.
- `performance.mark/measure` around an action; `PerformanceObserver` for long tasks and INP.
- Idle check: Performance monitor with no input should show near-zero CPU and no layouts/paints.
