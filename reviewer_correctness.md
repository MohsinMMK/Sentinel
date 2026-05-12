## Correctness & Runtime Safety Review

### 1. ValueNotifier Lifecycle — `lib/controllers/clock_notifier.dart`
- **Correct** (line 12–18, 34–38). `Timer` created in constructor and cancelled in `dispose`. `value = DateTime.now()` is safe because `DateTime` implements `==` via microsecond comparison, so every tick notifies listeners. Dart single-threaded event loop prevents timer callback from running after `_timer?.cancel()`.
- **Note**: `ClockNotifier` is never disposed in practice (singleton in `main.dart`), but the lifecycle code itself is correct.

### 2. AppController Disposal — `lib/controllers/app_controller.dart`
- **Correct** (line 1281–1290). `dispose()` calls `_clock.dispose()`, cancels every `_subscriptions`, removes every `_channels`, and invokes `super.dispose()`.
- **Blocker** (line 306): `initializeForUser` is called for each login but **appends** new subscriptions/channels without clearing old ones. Because `AppController` is a long-lived singleton (`main.dart`), `dispose()` never runs. When a new user logs in, old Supabase realtime subscriptions leak and old data (audit logs, reports, swap requests) remains in memory.
  - **Fix**: Add a `resetForLogout()` method that cancels subs, removes channels, clears all lists (`_colleagues`, `_swapRequests`, `_auditLog`, `_dailyStats`, etc.), resets `_currentUserId = null`, and sets `currentView = ViewType.dashboard`. Wire it into `app.dart` when `session == null`.
- **Note** (line 1283–1284): `_cancelSub` and `_removeChannel` ignore returned `Future`s. In production this is usually harmless, but any exception during teardown becomes an unhandled async error. Consider `unawaited(s.cancel())` or `await Future.wait([...])` if `dispose` is ever awaited.

### 3. NavigationBar Index Safety — `lib/widgets/bottom_nav.dart`
- **Blocker** (line 60–68): `index` is hard-mapped to `ViewType.reports => 4`, but `destinations` omits Reports when the user lacks permission. `index.clamp(0, destinations.length - 1)` clamps 4 → 3, so the nav **highlights Safety** while `_MainScreen._buildCurrentView()` (app.dart:228) still renders `ReportsScreen`. After a Lead switches to Reports then logs out, a Guard logging into the same controller instance sees Reports content with the Safety tab selected.
  - **Fix**: Reset `currentView` to `ViewType.dashboard` inside the new `resetForLogout()` method. Alternatively compute `selectedIndex` by looking up the matching destination in the list instead of a fixed switch.
- **Note**: `clamp` masks the root cause. Remove the clamp once the view state is reset properly.

### 4. SOS Button State — `lib/widgets/sos_button.dart`
- **Fixed** (line 131–145): `SosButtonLarge._handlePress` called `setState` after `await Future.delayed(const Duration(milliseconds: 100))` without a `mounted` check. If the widget was disposed during the delay, this threw `FlutterError: setState() called after dispose()`.
  - **Resolution**: Added `if (!mounted) return;` before the post-delay `setState`.
- **Correct**: `SosButton._triggerSos` has no `setState` after await; safe.

### 5. Edge Cases & Null Safety — `lib/controllers/app_controller.dart`
- **Fixed** (line 76–82): `selectedShift` getter used `orElse: () => _upcomingShifts.first` which throws `StateError` when the list is empty. Added `|| _upcomingShifts.isEmpty` guard.
- **Fixed** (line 921–927): `updateShiftColor` updated DB column `color_tag` while the fetch path reads `color_name`. The update was silently ignored. Changed to `color_name`.
- **Fixed** (line 1158–1168): `updateUserRole` used `_colleagues.firstWhere(..., orElse: () => _colleagues.first)`, crashing when the list is empty. Replaced with `indexWhere` + early return.
- **Blocker** (line 603): `_fetchSwapRequests` casts `json['shift']` directly to a Map without null check. If a referenced shift is deleted, `DateTime.parse(shiftJson['start_time'])` throws at runtime.
  - **Fix**: `if (shiftJson == null) return null;` (or skip the entry).
- **Note** (line 868–878): `markAllNotificationsRead` optimistically marks everything read locally before the DB confirms. If any network update fails, the UI stays out of sync with the server.
- **Note**: `nextShift` (line 91–97) correctly guards with `isEmpty` before `firstWhere`; safe.
- **Note**: No unit/widget tests exist for these paths.

### 6. Static Analysis
- `flutter analyze` passes with zero issues. `flutter test` directory missing.

---
**Summary of applied fixes**
1. `app_controller.dart:76` — added empty-list guard to `selectedShift`.
2. `app_controller.dart:921` — corrected DB column `color_tag` → `color_name`.
3. `app_controller.dart:1158` — replaced unsafe `firstWhere(orElse: _colleagues.first)` with `indexWhere` early return.
4. `sos_button.dart:131` — added `mounted` guard in `SosButtonLarge._handlePress`.

**Required follow-up**
- Implement `AppController.resetForLogout()` and call it from `app.dart` when `session == null` to prevent subscription leaks and cross-user data exposure.
- Add null guard for `json['shift']` in `_fetchSwapRequests`.
