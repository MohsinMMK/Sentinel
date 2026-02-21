-- Phase 10: Role-Based Access Control (RBAC)

-- Add CHECK constraint for valid roles
ALTER TABLE public.profiles
  ADD CONSTRAINT valid_role CHECK (role IN ('Guard', 'Concierge', 'Lead', 'Admin'));

-- RLS: Only Admins can update other users' roles
CREATE POLICY "Admins can update profiles"
  ON public.profiles FOR UPDATE TO authenticated
  USING (
    auth.uid() = id  -- users can update own profile
    OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin')
  );

-- RLS: Only Concierge+ can insert logs
CREATE POLICY "Concierge+ can insert logs"
  ON public.concierge_logs FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('Concierge', 'Lead', 'Admin'))
  );

-- RLS: Only Admin can insert shifts
CREATE POLICY "Admin can insert shifts"
  ON public.shifts FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin')
  );

-- RLS: Only Admin can delete shifts
CREATE POLICY "Admin can delete shifts"
  ON public.shifts FOR DELETE TO authenticated
  USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin')
  );
