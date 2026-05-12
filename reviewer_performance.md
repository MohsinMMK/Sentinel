# Performance Claim Validation Review

## 1. ClockNotifier Rebuild Isolation

### Correct
- `ClockNotifier` is a separate `ValueNotifier<DateTime>` (`lib/controllers/clock_notifier.dart:11`).
- `AppController` does **not** call `notifyListeners()` on clock ticks. The timer lives only inside `ClockNotifier`.
- `StatusBar` uses `ValueListenableBuilder<DateTime>` (`lib/widgets/status_bar.dart:46`) to wrap `_TimeDisplay`. Clock ticks rebuild **only** `_TimeDisplay`, not `_StatusIcons` or the container.

### Note
- `StatusBar` also wraps its entire body in `ListenableBuilder(listenable: controller)` (`lib/widgets/status_bar.dart:23`). Because `SentinelApp` already wraps `MaterialApp` in `ListenableBuilder(controller)` (`lib/app.dart:31`), every `AppController.notifyListeners()` rebuilds `StatusBar` from the parent tree **anyway**. The inner `ListenableBuilder` is redundant for controller-driven rebuilds.
- The `ValueListenableBuilder` ignores the emitted `DateTime` value (`builder: (context, _, __)`) and reads `controller.currentTimeString` instead (`lib/widgets/status_bar.dart:48`). This works but is semantically indirect.

### Quantified Impact
- Clock tick: **1 widget rebuilt** (`_TimeDisplay`).
- Any stream/user action: **entire `StatusBar` rebuilt** (container + row + icons + `_TimeDisplay`). With 5 realtime streams firing, this is ~5 unnecessary StatusBar rebuilds per minute under load.

---

## 2. RepaintBoundary in GlassCard

### Blocker / Note
- `RepaintBoundary` wraps the `BackdropFilter` (`lib/widgets/glass_card.dart:42`).
- `BackdropFilter` already creates its own compositing layer to sample the backdrop. Adding `RepaintBoundary` forces **another** layer boundary and an extra offscreen buffer.
- For glassmorphism, the dominant cost is the GPU blur itself (reading the backdrop texture). `RepaintBoundary` does **not** reduce this cost; it increases memory usage with negligible or negative frame-time impact.

### Recommendation
- Remove `RepaintBoundary` from `GlassCard`. If needed, place `RepaintBoundary` around **scrollable content inside** the card, not around the blur effect.

---

## 3. CachedNetworkImage Configuration

### Correct
- `CachedNetworkImage` in `SafetyScreen` (`lib/screens/safety_screen.dart:312-316`) has both `placeholder` and `errorWidget` configured.

### Note
- **No memory cache limits**: Missing `memCacheWidth` / `memCacheHeight`. Camera grid items render at roughly half screen width (e.g., ~540 px on 1080p phones). If source images are 1920x1080, Flutter decodes them at full resolution, wasting ~4x memory per image.
- **No disk cache limits**: No `maxWidthDiskCache` / `maxHeightDiskCache` set. Unbounded disk cache growth possible with many camera feeds.

### Quantified Impact
- 4 camera feeds × 1920×1080 RGBA = ~33 MB decoded memory instead of ~8 MB if cached to display size. Scales linearly with feed count.

---

## 4. NavigationBar Rebuilds

### Note
- `BottomNav.build` recreates the `destinations` list from scratch on every call (`lib/widgets/bottom_nav.dart:28-60`).
- `BottomNav` is inside `_MainScreen`, which rebuilds on every `AppController.notifyListeners()` because `SentinelApp` listens to the entire controller.
- `Badge` widgets read `controller.pendingIncomingSwapsCount` and `controller.pendingTasksCount`. These change infrequently, but the `Badge` subtree is rebuilt on **every** stream update, log keystroke, tab switch, etc.
- `destinations` is not memoized. `NavigationBar` receives a new list reference each time.

### Quantified Impact
- Every `notifyListeners()` → `BottomNav` rebuilds + 4-5 `NavigationDestination` widgets + 2 `Badge` evaluations. Minor widget work, but happens on **every** controller notification (potentially dozens per minute under realtime load).

---

## 5. Remaining Hotspots in AppController

### Critical: Global `ListenableBuilder` at Root
- `SentinelApp` wraps the **entire** `MaterialApp` in `ListenableBuilder(controller)` (`lib/app.dart:31`).
- **Every** `notifyListeners()` rebuilds `MaterialApp` → `_MainScreen` → `StatusBar` → `AppHeader` → current screen → `BottomNav` → all conditional modals. This is the single largest performance issue.
- Individual screens also wrap themselves in `ListenableBuilder(controller)` (e.g., `SafetyScreen` `lib/screens/safety_screen.dart:29`), making the inner listeners redundant because the parent already drives rebuilds.

### Frequent `notifyListeners()` Sources
| Location | Trigger | Frequency |
|---|---|---|
| `_handleLogsStream` (`app_controller.dart:274`) | `concierge_logs` stream change | Every DB insert/update/delete |
| `_handleSystemsStream` (`app_controller.dart:307`) | `building_systems` stream change | Every DB change |
| `_handleProtocolsStream` (`app_controller.dart:327`) | `safety_protocols` stream change | Every DB change |
| `_handleCameraFeedsStream` (`app_controller.dart:343`) | `camera_feeds` stream change | Every DB change |
| `_handleNotificationsStream` (`app_controller.dart:360`) | `notifications` stream change | Every DB change |
| `_fetchColleagues` (`app_controller.dart:223`) | Realtime channel callback | Every profile change |
| `_fetchShifts` (`app_controller.dart:378`) | Realtime channel callback | Every shift change |
| `_fetchSwapRequests` (`app_controller.dart:429`) | Realtime channel callback | Every swap change |
| `updateSearchQuery` (`app_controller.dart:681`) | User keystroke | Every character typed |
| `updateLogSearchQuery` / `updateLogTypeFilter` / etc. | User keystroke/selection | Every interaction |

### Double Notification Bug
- `setReportsPeriod` (`app_controller.dart:774`) calls `notifyListeners()`, then `_fetchReports()`, which calls `notifyListeners()` again at its end. Two back-to-back rebuilds for one user action.

### Search Keystrokes
- `updateSearchQuery` and `updateLogSearchQuery` call `notifyListeners()` on **every keystroke** with no debouncing. Typing a 10-character word triggers 10 full-app rebuilds.

---

## Summary

| Claim | Verdict | Evidence |
|---|---|---|
| Clock updates isolated to `StatusBar` | **Partially true** | `_TimeDisplay` isolated, but `StatusBar` still rebuilds on every controller notification due to parent `ListenableBuilder`. |
| `RepaintBoundary` helps performance | **False / Mildly harmful** | Adds extra compositing layer around an already-layered `BackdropFilter`. Increases memory. |
| `CachedNetworkImage` properly configured | **Partially true** | Placeholder/error widgets present. Missing memory/disk cache size limits. |
| `NavigationBar` rebuilds efficiently | **False** | `destinations` recreated every build; `BottomNav` rebuilds on every controller notification. |
| App has isolated rebuild scope | **False** | Root `ListenableBuilder` on `MaterialApp` causes full-tree rebuild on every stream and keystroke. |

### Highest-Impact Fixes (in order)
1. **Remove root `ListenableBuilder` from `SentinelApp`**. Move theme listening to a dedicated `AnimatedBuilder` or `ListenableBuilder` only around `ThemeMode`. Let `_MainScreen` read controller state via selective listeners or pass only needed values.
2. **Debounce search queries**. Throttle `updateSearchQuery` / `updateLogSearchQuery` to ~200-300 ms.
3. **Fix double notification in `setReportsPeriod`**. Remove `notifyListeners()` before `_fetchReports()`.
4. **Add `memCacheWidth` / `memCacheHeight`** to `CachedNetworkImage` in camera grid.
5. **Remove `RepaintBoundary`** from `GlassCard` or move it inward to child content.
