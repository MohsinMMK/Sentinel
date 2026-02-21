-- Safety Protocols table
CREATE TABLE public.safety_protocols (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  title text NOT NULL,
  category text NOT NULL,
  description text NOT NULL,
  is_favorite boolean DEFAULT false,
  created_at timestamptz DEFAULT now() NOT NULL
);
ALTER TABLE public.safety_protocols ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Authenticated users can read protocols" ON public.safety_protocols FOR SELECT TO authenticated USING (true);

-- Camera Feeds table
CREATE TABLE public.camera_feeds (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  name text NOT NULL,
  status text DEFAULT 'offline' NOT NULL,
  img_url text DEFAULT '' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL
);
ALTER TABLE public.camera_feeds ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Authenticated users can read cameras" ON public.camera_feeds FOR SELECT TO authenticated USING (true);

-- Seed protocols
INSERT INTO public.safety_protocols (title, category, description) VALUES
('Fire Emergency Protocol', 'Fire', 'Activate nearest fire alarm pull station. Call 911. Evacuate via nearest stairwell — never use elevators. Meet at designated assembly point. Account for all occupants using floor warden checklist.'),
('Active Threat Response', 'Security', 'Initiate lockdown via SOS system. Lock all entry points and shelter in place. Contact law enforcement immediately. Follow Run-Hide-Fight protocol. Do not engage unless no other option.'),
('Medical Emergency', 'Medical', 'Call 911 and provide location details. Retrieve AED from nearest station if cardiac arrest suspected. Do not move the patient unless in immediate danger. Assign someone to meet paramedics at building entrance.'),
('Bomb Threat Procedure', 'Security', 'Do not hang up if threat received by phone — gather details (location, time, description). Notify building management and call 911. Do not use radios or cell phones near suspected device. Evacuate minimum 300ft from building.'),
('Evacuation Plan', 'Fire', 'Sound building-wide alarm. Direct occupants to nearest marked exit stairwell. Ensure mobility-impaired occupants are assisted to areas of refuge. Floor wardens sweep all rooms and restrooms. Report all-clear to incident commander at assembly point.'),
('Severe Weather Shelter', 'Weather', 'Move all occupants to interior rooms on lowest floor away from windows. Monitor NOAA weather radio for updates. Secure outdoor furniture and signage. Do not allow re-entry to upper floors until all-clear is issued.');

-- Seed camera feeds
INSERT INTO public.camera_feeds (name, status, img_url) VALUES
('Main Lobby', 'live', 'https://picsum.photos/seed/lobby/640/360'),
('Parking Garage B1', 'live', 'https://picsum.photos/seed/garage/640/360'),
('East Stairwell', 'offline', ''),
('Loading Dock', 'recording', 'https://picsum.photos/seed/dock/640/360'),
('Pool Area', 'live', 'https://picsum.photos/seed/pool/640/360'),
('Rooftop Access', 'offline', '');
