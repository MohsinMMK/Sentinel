-- Phase 13: Reports & Analytics

CREATE OR REPLACE VIEW public.daily_stats AS
SELECT
  d.date,
  COALESCE(logs.log_count, 0) AS log_count,
  COALESCE(logs.incident_count, 0) AS incident_count,
  COALESCE(logs.sos_count, 0) AS sos_count,
  COALESCE(shifts.shift_count, 0) AS shift_count,
  COALESCE(swaps.swap_count, 0) AS swap_count,
  COALESCE(swaps.approved_count, 0) AS approved_count,
  COALESCE(swaps.declined_count, 0) AS declined_count
FROM (
  SELECT generate_series(
    CURRENT_DATE - INTERVAL '90 days',
    CURRENT_DATE,
    '1 day'::interval
  )::date AS date
) d
LEFT JOIN (
  SELECT
    (timestamp AT TIME ZONE 'UTC')::date AS date,
    COUNT(*) AS log_count,
    COUNT(*) FILTER (WHERE type = 'incident') AS incident_count,
    COUNT(*) FILTER (WHERE title = 'EMERGENCY SOS TRIGGERED') AS sos_count
  FROM public.concierge_logs
  GROUP BY 1
) logs ON logs.date = d.date
LEFT JOIN (
  SELECT
    (start_time AT TIME ZONE 'UTC')::date AS date,
    COUNT(*) AS shift_count
  FROM public.shifts
  GROUP BY 1
) shifts ON shifts.date = d.date
LEFT JOIN (
  SELECT
    (timestamp AT TIME ZONE 'UTC')::date AS date,
    COUNT(*) AS swap_count,
    COUNT(*) FILTER (WHERE status = 'approved') AS approved_count,
    COUNT(*) FILTER (WHERE status = 'declined') AS declined_count
  FROM public.swap_requests
  GROUP BY 1
) swaps ON swaps.date = d.date;
