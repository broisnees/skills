# Qt / QML / Qt Quick playbook

Real causes found in a 500-clip video editor, with the fix and the measured gain. Look for more of the same in any Qt Quick app.

## Bindings and scroll

- **Every delegate bound to the scroll position.** `visible: x + width >= panel.viewLeft && ...` plus `visLeft: panel.viewLeft - x` on 1,000 clips: every scroll pixel re-ran 3,000 bindings, and off-screen clips' `visLeft` changed every time, cascading into their hidden thumbnails and waveforms.
  Fix: quantized cull bounds on the panel (`cullLeft: Math.floor(contentX / 256) * 256 - 512`), and short-circuit hidden items so they stop reading scroll: `visLeft: visible ? Math.max(0, panel.viewLeft - x) : 0`. QML records dependencies per evaluation, so a hidden item no longer depends on scroll. Pan step 2.8 -> 0.3 ms.
- **Seek scrolls the timeline.** An `onPositionChanged` that sets `contentX` pays the whole scroll cascade on every seek. Keep scroll cheap first.

## Repeaters, models, delegates

- **Repeater keyed on a JS array.** `model: previews.renderBar` (a new list every edit) destroyed and rebuilt every segment, each with a ToolTip and a 5-row Menu. Fix: `model: list.length`, delegate reads `readonly property var entry: list[index] || ({})`. Ripple edit 96 -> 41 ms.
- **Per-delegate heavy children.** One `PMenu`/`Menu` per row, one ToolTip per row. Fix: one shared menu at panel level with a `property var picked`; tooltip inside `Loader { active: mouse.containsMouse }`.
- **Track headers / mixer strips on a JS array** rebuilt tens of thousands of objects per clip drop; same count-keyed fix (1,364 -> 95 ms).
- Prefer a C++ `QAbstractListModel` with real `beginInsertRows` and `dataChanged(roles)` for big lists.
- **`dataChanged` with no roles.** `emit dataChanged(idx, idx)` tells the delegate every role changed: a ripple that shifted 500 clips made each re-read ~45 roles and re-run every binding (57% of the edit). Name the roles that changed (a moved clip: `{StartRole}` plus anything placed relative to start). Ripple 32.7 -> 18.6 ms, undo 33 -> 19 ms.
- **Every delegate fully built at load.** A model reset created all 1,000 clip delegates with thumbnails, waveforms, labels and six mouse areas each (0.9 ms a clip). Put heavy delegate content in `Loader { anchors.fill: parent; active: delegate.visible; sourceComponent: Component { Item { ... } } }` driven by the culling bounds; keep sibling stacking by giving the Loader the children's `z`. Startup 2.4 -> 1.8 s, footprint -30%, QML objects halved. Trade-off: entering an unbuilt region costs a few ms.

## Hidden work

- **Images load while hidden.** An `Image { source: ... }` inside an invisible item still fetches. 500 off-screen clips each requested an exact-frame 4K thumbnail at load: 300 % CPU without end. Fix: include visibility in the condition that sets `source` (`shown: clipItem.visible && ...`). When `source` becomes "", the async image response is cancelled.
- **Hidden panels refreshing on edits.** Use the stale pattern: `onVisibleChanged: if (visible && stale) refresh()`.
- **Closed menus evaluating rows.** `enabled: command && menu.visible ? Ui.commandEnabled(command) : true`.

## Gotchas

- **Canvas repaints on every size change, visible or not.** Hidden monitor rulers, grids and overlays (up to 1144x242, rulers drawing text on the CPU) redrew on every divider and window resize step. Keep a hidden Canvas at 1x1 (`width: visible ? parent.width : 1`) and repaint once in `onVisibleChanged`; guard `requestPaint()` calls with `visible`. Divider drag GUI CPU per step 8-12 ms -> 4-5 ms.
- **Shape items can draw past a scrolled parent's clip** (seen with both CurveRenderer and GeometryRenderer, Qt 6.12, Metal): badge icons of list tiles scrolled out of a Flickable showed over the panels above. Icons are better as cached images: an image provider that paints the glyph path with QPainter at device pixel ratio, shown in an `Image` (clips correctly, one texture shared by every instance).
- **Layout that reacts to a drag starting.** Revealing empty dock frames as soon as any tab drag began resized every panel under the pointer. Reveal a drop target only when the pointer approaches it, and keep it until the drag ends.
- **ApplicationWindow safe-area walk.** Qt 6.9+ walks the whole item tree (`QQuickSafeArea::updateSafeAreasRecursively`) on every window resize; setting paddings to 0 does not stop it. Its cost scales with live item count, another reason to build delegates lazily.

- **Loader with a size resizes its item.** `Loader { anchors.fill: parent; sourceComponent: Shape { width: 24; scale: s } }` forced the 24-unit shape into the 16 px box before scaling: every icon off-centre. Use `anchors.centerIn: parent` without size when the item has its own size.
- **JavaScript automatic semicolon insertion.** A line starting with `(` continues the previous line: `select(item, 0)\n(cond ? a : b).popup()` calls `select(...)(...)`. Assign to a const first.
- **Popup work is deferred.** `menu.popup(); menu.close()` in one JS turn costs nothing; measure open to next `frameSwapped`.
- **ToolTip/Menu/Popup are Controls**: creating them is expensive (deferred contentItem, layouts). Never per row.

## C++ side

- **One broad `changed`/`stateChanged` signal** with many listeners: time each listener (`QElapsedTimer` around each, `qInfo`), then narrow.
- **O(intervals x items)**: a render bar called `cost(frame)` per interval, each scanning all clips (22 ms per edit). Fix: precompute per-item flags, sort by start, sweep intervals with an active set. Prove equality with a unit test over every frame.
- **O(n^2) with expensive calls inside**: duplicate detection evaluated `sourceAt` (time remap) for both clips of every pair: 125,000 calls per edit. Fix: per-item value computed once.
- **Background decoders with monitor features on**: a scrub cache (384 MB per decoder) filled by thumbnail threads that jump backwards. Fix: per-use options (`setScrubCache(false)`), single-threaded codecs on worker threads.

## Measuring in Qt

- First check the renderer: log `QQuickWindow::graphicsApi()` / the app's "interface renderer" line. A crash guard that fell back to the software renderer (`QSGSoftwareRenderLoop` in samples, graphics API 1) makes the GUI thread rasterize everything.
- Isolate scripted runs from the user's profile with the app's own variable (here `A1EDIT_HOME`); on macOS `QStandardPaths` ignores `HOME`, so killed test runs can poison real settings and crash guards.

- Frame latency in a script: `win.frameSwapped.connect(...)`, set `t0 = Date.now()` before the action, record at the next swap.
- Idle redraws: count `frameSwapped` for 5 s with no input. Expect 0 (hover over the window makes redraws; keep the pointer away).
- QML profiler: `qmlprofiler --record on -o t.qtd -- app`; count created objects and binding evaluations per action rather than trusting nested durations.
- Offscreen platform (`QT_QPA_PLATFORM=offscreen`) is fine for logic tests, not for frame timing; use the real window and GPU for timings.
- macOS: `sample PID 5`, `footprint PID`, `heap -s PID`, `MallocStackLogging=1` then `malloc_history PID -allBySize` (see measure.md).

## Checklist for a new QML component

- [ ] Repeater/ListView model is a count, a C++ model, or a stable keyed model, not a recomputed array.
- [ ] No Menu/ToolTip/Popup/Dialog per delegate.
- [ ] Nothing in a delegate reads scroll position unless visible; visibility uses quantized bounds.
- [ ] Images/thumbnails only requested when visible; `sourceSize` set to display size; `asynchronous: true`.
- [ ] No Timer running while hidden or idle.
- [ ] No JS allocation per frame in hot bindings.
- [ ] Rare panels/dialogs behind a Loader.
