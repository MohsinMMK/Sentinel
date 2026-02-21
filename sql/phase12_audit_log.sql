-- Phase 12: Audit Log & Activity Feed

CREATE TABLE IF NOT EXISTS public.audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  action text NOT NULL,
  target_type text,
  target_id uuid,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;

-- RLS: Lead+ can read audit log
CREATE POLICY "Lead+ can view audit log"
  ON public.audit_log FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('Lead', 'Admin')));

-- RLS: Authenticated can insert audit log
CREATE POLICY "Authenticated can insert audit log"
  ON public.audit_log FOR INSERT TO authenticated
  WITH CHECK (actor_id = auth.uid());

-- Trigger: audit on role change
CREATE OR REPLACE FUNCTION audit_on_role_change()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.role IS DISTINCT FROM NEW.role THEN
    INSERT INTO public.audit_log (actor_id, action, target_type, target_id, metadata)
    VALUES (auth.uid(), 'role_change', 'profile', NEW.id,
      jsonb_build_object('old_role', OLD.role, 'new_role', NEW.role, 'user_name', NEW.name));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_audit_role_change ON public.profiles;
CREATE TRIGGER trg_audit_role_change
  AFTER UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION audit_on_role_change();

-- Trigger: audit on shift insert
CREATE OR REPLACE FUNCTION audit_on_shift_insert()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.audit_log (actor_id, action, target_type, target_id, metadata)
  VALUES (auth.uid(), 'shift_create', 'shift', NEW.id,
    jsonb_build_object('role', NEW.role, 'location', NEW.location, 'start_time', NEW.start_time::text));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_audit_shift_insert ON public.shifts;
CREATE TRIGGER trg_audit_shift_insert
  AFTER INSERT ON public.shifts
  FOR EACH ROW EXECUTE FUNCTION audit_on_shift_insert();

-- Trigger: audit on shift delete
CREATE OR REPLACE FUNCTION audit_on_shift_delete()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.audit_log (actor_id, action, target_type, target_id, metadata)
  VALUES (auth.uid(), 'shift_delete', 'shift', OLD.id,
    jsonb_build_object('role', OLD.role, 'location', OLD.location));
  RETURN OLD;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_audit_shift_delete ON public.shifts;
CREATE TRIGGER trg_audit_shift_delete
  AFTER DELETE ON public.shifts
  FOR EACH ROW EXECUTE FUNCTION audit_on_shift_delete();

-- Trigger: audit on swap response
CREATE OR REPLACE FUNCTION audit_on_swap_response()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status AND NEW.status IN ('approved', 'declined') THEN
    INSERT INTO public.audit_log (actor_id, action, target_type, target_id, metadata)
    VALUES (auth.uid(),
      CASE WHEN NEW.status = 'approved' THEN 'swap_approve' ELSE 'swap_decline' END,
      'swap_request', NEW.id,
      jsonb_build_object('shift_id', NEW.shift_id, 'requestor_id', NEW.requestor_id));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_audit_swap_response ON public.swap_requests;
CREATE TRIGGER trg_audit_swap_response
  AFTER UPDATE ON public.swap_requests
  FOR EACH ROW EXECUTE FUNCTION audit_on_swap_response();
