-- Phase 11: Shift Management
-- Add colleague_id and notes columns to shifts if not present

ALTER TABLE public.shifts ADD COLUMN IF NOT EXISTS colleague_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL;
ALTER TABLE public.shifts ADD COLUMN IF NOT EXISTS notes text DEFAULT '';

-- RLS: Admin can UPDATE shifts
DROP POLICY IF EXISTS "Admin can update shifts" ON public.shifts;
CREATE POLICY "Admin can update shifts"
  ON public.shifts FOR UPDATE TO authenticated
  USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin'))
  WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin'));

-- RLS: Admin can DELETE shifts
DROP POLICY IF EXISTS "Admin can delete shifts" ON public.shifts;
CREATE POLICY "Admin can delete shifts"
  ON public.shifts FOR DELETE TO authenticated
  USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin'));
