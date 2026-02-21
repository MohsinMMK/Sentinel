ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS avatar_url text;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS contact_number text;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS availability_status text DEFAULT 'available';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS shift_preferences jsonb DEFAULT '[]'::jsonb;
