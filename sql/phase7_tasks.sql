-- Ensure tasks column exists (may already exist as JSONB)
ALTER TABLE public.shifts ADD COLUMN IF NOT EXISTS tasks jsonb DEFAULT '[]'::jsonb;
