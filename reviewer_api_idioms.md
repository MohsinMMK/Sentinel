# Flutter API Correctness & Idioms Review

## Files Reviewed
- `lib/widgets/sos_button.dart`
- `lib/widgets/bottom_nav.dart`
- `lib/widgets/status_bar.dart`

---

## Correct

### 1. RepeatingAnimationBuilder (`sos_button.dart`, lines 38–41, 129–132)
- Constructor params match official docs (`animatable`, `duration`, `curve`, `repeatMode`, `builder`).
- `builder` signature is `Widget Function(BuildContext, T, Widget?)` — third param is indeed `child`.
- `RepeatMode.reverse` exists in `flutter/widgets.dart`.
- Docs: https://api.flutter.dev/flutter/widgets/RepeatingAnimationBuilder-class.html

### 2. NavigationBar API (`bottom_nav.dart`, lines 75–84)
- `indicatorColor`, `indicatorShape`, `labelBehavior`, `backgroundColor`, `elevation` are all valid `NavigationBar` constructor params in Flutter 3.41.
- `indicatorShape` accepts `ShapeBorder?`; `RoundedRectangleBorder` is valid.
- `labelBehavior: NavigationDestinationLabelBehavior.alwaysShow` is a valid enum value and is the M3 default.
- Docs: https://api.flutter.dev/flutter/material/NavigationBar-class.html

### 3. Badge Widget (`bottom_nav.dart`, lines 37–40, 45–48)
- `Badge(isLabelVisible: ..., child: Icon(...))` matches M3 API.
- `Badge` returns a `Widget`, so nesting inside `NavigationDestination.icon` is valid.
- Docs: https://api.flutter.dev/flutter/material/Badge-class.html

### 4. ValueListenableBuilder (`status_bar.dart`, lines 40–46)
- Generic `ValueListenableBuilder<DateTime>` is correct.
- `valueListenable: controller.clockNotifier` is wired to a `ValueListenable<DateTime>`.
- Builder signature `(BuildContext context, DateTime value, Widget? child)` matches `ValueWidgetBuilder<T>`.
- Docs: https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html

### 5. Modern Widgets & No Deprecated APIs
- Uses `ListenableBuilder` (Flutter 3.10+) instead of legacy `AnimatedBuilder` for `Listenable`.
- Uses `Color.withValues(alpha: ...)` consistently — correct for Flutter 3.35+ wide-gamut color API.
- No `Radio`, `DropdownButtonFormField.value`, or `Supabase.initialize(authCallbackUrlHostname)` usage in these files.

---

## Note

### N1. Pointless AnimatedSwitcher (`sos_button.dart`, lines 88–96)
`AnimatedSwitcher` wraps an `Icon` whose only varying property is `key: ValueKey(_isPressed)`. Icon color, size, and glyph are identical in both states, producing a no-op fade transition. Remove `AnimatedSwitcher` and assign key directly to `Container` or omit entirely.

### N2. Badge Missing on selectedIcon (`bottom_nav.dart`, lines 37–40, 45–48)
`Badge` only wraps `icon`, not `selectedIcon`. When tab is active, the badge dot disappears. Likely unintended — wrap both or factor into a helper.

### N3. ValueListenableBuilder Value Ignored (`status_bar.dart`, lines 42–44)
Builder receives `DateTime value` as `_` but reads `controller.currentTimeString` instead. Works because notifier triggers rebuild, but defeats the widget’s value-passing purpose. Prefer formatting `value` directly or use `ListenableBuilder` if only the notification matters.

### N4. Glassmorphic NavigationBar (`bottom_nav.dart`, lines 62–85)
`BackdropFilter` + transparent `backgroundColor` deviates from M3 surface-container color/elevation spec, but does not violate any API contract. Purely visual/architectural choice.

---

## Blocker
None.

## Fixed
None.
