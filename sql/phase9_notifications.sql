-- Notifications table
CREATE TABLE public.notifications (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  type text NOT NULL,
  title text NOT NULL,
  body text NOT NULL,
  is_read boolean DEFAULT false,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now() NOT NULL
);
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users read own notifications" ON public.notifications FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Users update own notifications" ON public.notifications FOR UPDATE TO authenticated USING (auth.uid() = user_id);

-- Trigger: SOS/incident log creates notification for all users
CREATE OR REPLACE FUNCTION public.notify_on_incident() RETURNS trigger AS $$
BEGIN
  IF NEW.type = 'incident' THEN
    INSERT INTO public.notifications (user_id, type, title, body, metadata)
    SELECT p.id, 'sos', 'Incident Reported', NEW.title, jsonb_build_object('log_id', NEW.id)
    FROM public.profiles p;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
CREATE TRIGGER trg_notify_incident AFTER INSERT ON public.concierge_logs
  FOR EACH ROW EXECUTE FUNCTION public.notify_on_incident();

-- Trigger: swap request creates notification for target user
CREATE OR REPLACE FUNCTION public.notify_on_swap() RETURNS trigger AS $$
BEGIN
  INSERT INTO public.notifications (user_id, type, title, body, metadata)
  VALUES (NEW.target_id, 'swap', 'Swap Request Received',
    'You have a new shift swap request', jsonb_build_object('swap_id', NEW.id));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
CREATE TRIGGER trg_notify_swap AFTER INSERT ON public.swap_requests
  FOR EACH ROW EXECUTE FUNCTION public.notify_on_swap();

-- Trigger: building system error creates notification for all users
CREATE OR REPLACE FUNCTION public.notify_on_system_error() RETURNS trigger AS $$
BEGIN
  IF NEW.status = 'error' AND (OLD.status IS NULL OR OLD.status != 'error') THEN
    INSERT INTO public.notifications (user_id, type, title, body, metadata)
    SELECT p.id, 'system', NEW.name || ' Alert', 'System status: ERROR',
      jsonb_build_object('system_id', NEW.id)
    FROM public.profiles p;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
CREATE TRIGGER trg_notify_system AFTER INSERT OR UPDATE ON public.building_systems
  FOR EACH ROW EXECUTE FUNCTION public.notify_on_system_error();
