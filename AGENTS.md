# Sentinel — Agent Guide

## Overview
Sentinel is a Flutter building-operations dashboard with Supabase backend. It provides real-time concierge desk management, shift scheduling, safety protocols, SOS alerts, and analytics — all behind a role-based access system.

## Tech Stack
- **Flutter 3.35+** (Dart ≥3.5) with Material 3 & glassmorphism UI
- **Supabase** (`supabase_flutter ^2.12.0`) — Auth, PostgreSQL, real-time streams, RLS
- **State**: Single `AppController` (ChangeNotifier + ListenableBuilder) — no external state packages
- **Fonts**: Google Fonts 8.x (Roboto body, Outfit headlines)
- **Packages**: `intl ^0.20.2`, `flutter_animate ^4.5.0`, `gap ^3.0.1`

### Flutter 3.35 Notes
- `Radio` widget deprecated → use `RadioGroup` if adding radio buttons
- `DropdownButtonFormField.value` deprecated → use `initialValue`
- `Supabase.initialize()` no longer accepts `authCallbackUrlHostname` (auto-detected)

## Project Structure
```
lib/
├── main.dart                     # Entry point, Supabase.initialize()
├── app.dart                      # Root widget, themes, auth gate, overlay stack
├── controllers/
│   └── app_controller.dart       # All app state & business logic (~1350 lines)
├── services/
│   └── supabase_service.dart     # DB accessors, auth, realtime helpers
├── models/
│   ├── models.dart               # Barrel export
│   ├── audit_entry.dart          # Audit log entry
│   ├── building_system.dart      # HVAC/elevator/fire/garage
│   ├── camera_feed.dart          # Surveillance feed
│   ├── colleague.dart            # Team member profile
│   ├── daily_stats.dart          # Reports aggregate row
│   ├── log_entry.dart            # Concierge desk log
│   ├── notification.dart         # In-app notification
│   ├── protocol.dart             # Safety protocol
│   ├── shift.dart                # Shift + ShiftTask + WeekDay
│   └── user_role.dart            # UserRole & Permission enums
├── screens/
│   ├── login_screen.dart         # Email/password auth
│   ├── dashboard_screen.dart     # Home: stats, clock, quick actions
│   ├── shifts_screen.dart        # Schedule calendar + swap board
│   ├── concierge_screen.dart     # Filterable log list
│   ├── safety_screen.dart        # Protocols + camera feeds
│   └── reports_screen.dart       # Analytics (Lead+ only)
├── widgets/
│   ├── widgets.dart              # Barrel export
│   ├── glass_card.dart           # Glassmorphic container (used everywhere)
│   ├── bottom_nav.dart           # 4-5 tab nav (Reports for Lead+)
│   ├── app_header.dart           # Top bar with notifications/avatar
│   ├── status_bar.dart           # Time + signal icons
│   ├── sos_button.dart           # Floating SOS FAB (Lead+)
│   ├── sos_dialog.dart           # SOS confirmation overlay
│   ├── add_log_modal.dart        # Create concierge log
│   ├── shift_details_modal.dart  # Shift info, tasks, notes, color
│   ├── create_shift_modal.dart   # Create shift form (Admin)
│   ├── swap_modal.dart           # Request shift swap
│   ├── settings_modal.dart       # Preferences + activity log link
│   ├── notifications_modal.dart  # Notification center
│   ├── admin_panel_modal.dart    # User role management (Admin)
│   └── audit_log_modal.dart      # Activity feed (Lead+)
└── utils/
    └── color_utils.dart          # Shift color mapping
sql/                              # Applied Supabase migrations
```

## Role & Permission System
| Role      | Level | Key Permissions |
|-----------|-------|-----------------|
| Guard     | 0     | Read-only |
| Concierge | 1     | createLogs, manageTasks, requestSwaps |
| Lead      | 2     | + approveSwaps, resolveIssues, triggerSos, viewAuditLog, viewReports |
| Admin     | 3     | + createShifts, manageUsers |

Permissions checked via `controller.hasPermission(Permission.xxx)`. RLS enforces server-side.

## Navigation
`ViewType` enum: `dashboard | shifts | concierge | safety | reports`
- Bottom nav shows 4 tabs for all users; 5th "Reports" tab for Lead+
- Modals are stacked overlays in `app.dart` (up to 8 simultaneously)

## Key Patterns

### State Management
- `AppController` holds ALL state — no separate providers
- `ListenableBuilder` wraps each screen for reactive rebuilds
- Live clock: `_now` updated every 1s via `Timer.periodic`

### Supabase Integration (supabase_flutter 2.12.0)
- **Realtime via Channels**: All realtime uses `channel('public:table').onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: ..., callback: ...).subscribe()` pattern (see `SupabaseService.subscribeToTable()`)
- **Streams**: `conciergeLogs`, `buildingSystems`, `safetyProtocols`, `cameraFeeds`, `notifications` use `.stream(primaryKey: ['id'])`
- **Channels**: `profiles`, `shifts`, `swap_requests` use `subscribeToTable()` → refetch pattern
- **Joins**: `swap_requests` fetched with `requester:profiles!requestor_id(*)` syntax
- **Views**: `daily_stats` is a Postgres VIEW for reporting aggregates
- **Realtime tip**: New tables have realtime disabled by default — enable via Supabase dashboard replication settings. For UPDATE/DELETE `old` data, set `REPLICA IDENTITY FULL` on the table

### UI Conventions
- **GlassCard**: BackdropFilter blur, semi-transparent bg, rounded 24px
- **Bottom sheets**: 32px radius, 24px padding, drag handle, scrim 0.5
- **Colors**: indigo (primary), emerald (success), amber (warning), rose (error), purple (secondary)
- **Labels**: 11px, weight 900, letter-spacing 1-2
- **Empty states**: 64px icon circle + title + subtitle in GlassCard

### Data Flow
1. `main.dart` → `Supabase.initialize()` → `SentinelApp(controller)`
2. `app.dart` → `StreamBuilder<AuthState>` gates login vs main screen
3. Auth success → `controller.initializeForUser(userId)` → fetches profile, starts streams
4. Streams/channels fire → handler maps JSON to models → `notifyListeners()`
5. UI rebuilds via `ListenableBuilder`

### Error Handling
- All DB ops wrapped in `try-catch` → `debugPrint` (no user-facing errors)
- Permission checks before every mutation
- Optimistic updates for favorites; stream-based for logs/systems

## Database Tables
| Table | Key Columns | Real-time |
|-------|-------------|-----------|
| profiles | id, name, role, availability_status | channel |
| shifts | id, role, location, start/end_time, color_name, colleague_id, tasks, notes | channel |
| concierge_logs | id, user_id, title, type, status, timestamp | stream |
| swap_requests | id, shift_id, requestor_id, target_id, status | channel |
| building_systems | id, name, status, icon_type | stream |
| safety_protocols | id, title, category, description, is_favorite | stream |
| camera_feeds | id, name, status, img_url | stream |
| notifications | id, user_id, type, title, body, is_read | stream |
| audit_log | id, actor_id, action, target_type, metadata | channel |
| daily_stats | VIEW: date, log/incident/sos/shift/swap counts | — |

## Adding Features Checklist
1. Add model in `lib/models/`, export from `models.dart`
2. Add DB accessor in `supabase_service.dart` if new table
3. Add state + fetch + actions in `app_controller.dart`
4. Add permission in `user_role.dart` if gated
5. Create widget/screen following glass card + bottom sheet patterns
6. Wire overlay in `app.dart` stack or add to `ViewType` + `bottom_nav.dart`
7. Write SQL migration in `sql/` with RLS policies
