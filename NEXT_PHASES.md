# Sentinel Next Phases: Future Roadmap

This document outlines the proposed roadmap for fully migrating the remaining features to the Supabase backend and enhancing the application architecture.

## Phase 6: Safety Protocols & Cameras Migration

Currently, `Protocol` and `CameraFeed` models have no associated tables in Supabase, and their respective lists in `AppController` (`_safetyProtocols` and `_cameraFeeds`) are empty.

- **Action:** Create `safety_protocols` and `camera_feeds` tables in Supabase.
- **Action:** Configure Row Level Security (RLS) for both tables.
- **Action:** Seed the database with initial real-world dummy data for protocols (e.g., Fire Protocol, Active Shooter Protocol) and camera feeds.
- **Action:** Refactor `AppController` to load these using `_supabase.safetyProtocols.select()` and implement real-time streams if dynamic updates (like offline cameras) are required.

## Phase 7: Shift Tasks Persistence

While Shifts are managed in Supabase, the individual `tasks` within a shift are currently stored but not synced. `AppController` methods `addTask`, `removeTask`, and `toggleTaskCompletion` only modify the local state.

- **Action:** Refactor `addTask`, `removeTask`, and `toggleTaskCompletion` in `AppController` to properly mutate the `tasks` JSONB array column in the `shifts` table.
- **Action:** Ensure race conditions don't corrupt the JSONB payload when multiple managers attempt to add tasks to the exact same shift simultaneously (or consider normalizing tasks to their own `shift_tasks` table).

## Phase 8: Colleague Directory & Availability Profiles

The Colleague profiles feature currently only pulls basic information (`name`, `role`, `id`) from the `auth.users` linked `profiles` table.

- **Action:** Extend the `profiles` schema to include richer attributes: `availability_schedule`, `contact_number`, `shift_preferences`, and `avatar_url`.
- **Action:** Build out a robust Colleague UI view allowing shift managers to see availability when manually assigning shifts.

## Phase 9: Real-time Notifications Engine

Features like the `pushNotifications` toggle are currently local-only placeholders. The app needs a dedicated real-time notifications system.

- **Action:** Create a purely backend `notifications` table.
- **Action:** Implement Supabase Postgres Functions/Triggers to auto-create notification records when an SOS is triggered, a Swap Request is received, or a high-priority incident log is posted.
- **Action:** Create a `NotificationsProvider` in Flutter subscribed to the `notifications` stream to trigger in-app snackbars or update a notification badge.

## Phase 10: Role-Based Access Control (RBAC) Enforcement

The user is currently hardcoded locally as "Lead Concierge & Security".

- **Action:** Implement strict RBAC in the UI side based on the `role` field from the Supabase `profiles` table.
- **Action:** Ensure Guards cannot approve Shift Swap requests.
- **Action:** Ensure Managers have access to additional schedule creation tooling on the Shifts Board not visible to regular Concierge staff.
