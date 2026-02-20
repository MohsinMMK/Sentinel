import { Component, signal, computed, ChangeDetectionStrategy, OnInit, DestroyRef, inject } from '@angular/core';
import { CommonModule } from '@angular/common';

type ViewType = 'dashboard' | 'shifts' | 'concierge' | 'safety';
type SosState = 'idle' | 'confirming' | 'active';

interface ShiftTask {
  id: string;
  desc: string;
  completed: boolean;
}

interface Shift {
  id: string;
  day: string;
  date: string; // MM/DD format
  fullDate: string; // YYYY-MM-DD
  time: string;
  role: string;
  location: string;
  isToday: boolean;
  color?: string;
  tasks?: ShiftTask[];
  notes?: string;
}

interface LogEntry {
  id: string;
  type: 'visitor' | 'package' | 'incident' | 'request' | 'maintenance';
  title: string;
  subtitle: string;
  time: string;
  date: string; // YYYY-MM-DD
  status: 'pending' | 'completed' | 'active';
}

interface Protocol {
  id: string;
  title: string;
  category: string;
  description: string;
  isFavorite?: boolean;
}

interface Colleague {
  id: string;
  name: string;
  initials: string;
  color: string;
}

interface SwapRequest {
  id: string;
  type: 'incoming' | 'outgoing';
  colleague: Colleague;
  shift: Shift;
  status: 'pending' | 'approved' | 'declined';
}

interface BuildingSystem {
  id: string;
  name: string;
  status: 'operational' | 'warning' | 'error';
  iconType: 'elevator' | 'hvac' | 'garage' | 'fire';
}

interface CameraFeed {
  id: string;
  name: string;
  status: 'live' | 'offline' | 'recording';
  imgUrl: string;
}

interface WeekDay {
  fullDate: string;
  dayName: string;
  dayNum: string;
  isToday: boolean;
  hasShift: boolean;
}

@Component({
  selector: 'app-root',
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './app.component.html'
})
export class AppComponent implements OnInit {
  private destroyRef = inject(DestroyRef);

  // Live Time Engine
  now = signal<Date>(new Date());
  
  currentTimeString = computed(() => {
    return this.now().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  });

  greeting = computed(() => {
    const h = this.now().getHours();
    if (h < 12) return 'morning';
    if (h < 18) return 'afternoon';
    return 'evening';
  });

  // Theme & Settings State
  isDarkMode = signal<boolean>(false);
  isSettingsOpen = signal<boolean>(false);
  
  // Extra Settings
  pushNotifications = signal<boolean>(true);
  criticalAlerts = signal<boolean>(true);
  hapticFeedback = signal<boolean>(true);

  currentView = signal<ViewType>('dashboard');
  sosState = signal<SosState>('idle');
  
  // Clock In State
  isClockedIn = signal<boolean>(false);
  clockInTime = signal<Date | null>(null);
  
  // Add Log State
  isAddLogOpen = signal<boolean>(false);
  defaultLogType = signal<LogEntry['type']>('visitor');
  newLogDate = signal<string>('');
  newLogTime = signal<string>('');

  selectedShiftId = signal<string | null>(null);
  selectedShift = computed(() => this.upcomingShifts().find(s => s.id === this.selectedShiftId()) || null);

  // Customization
  shiftColors = ['indigo', 'emerald', 'amber', 'rose', 'purple', 'slate'];

  // Safety Protocols filtering
  safetyTab = signal<'protocols' | 'cameras'>('protocols');
  searchQuery = signal<string>('');
  selectedCategory = signal<string>('All');

  // Concierge Logs filtering
  logSearchQuery = signal<string>('');
  logTypeFilter = signal<string>('All');
  logDateFilter = signal<string>('Today');
  logStatusFilter = signal<string>('All');
  customDateStart = signal<string>('');
  customDateEnd = signal<string>('');
  logTypes = ['All', 'package', 'visitor', 'maintenance', 'incident', 'request'];

  userName = signal("Alex Carter");
  userRole = signal("Lead Concierge & Security");

  // Shift Swapping State
  shiftsTab = signal<'schedule' | 'board'>('schedule');
  activeSwapModalShiftId = signal<string | null>(null);
  selectedColleagueIdForSwap = signal<string | null>(null);

  // Calendar UI State
  weekCalendar = signal<WeekDay[]>([]);
  selectedScheduleDate = signal<string>('');

  colleagues: Colleague[] = [
    { id: 'c1', name: 'Sarah Jenkins', initials: 'SJ', color: 'bg-pink-100 text-pink-700 dark:bg-pink-500/20 dark:text-pink-300' },
    { id: 'c2', name: 'Marcus Chen', initials: 'MC', color: 'bg-blue-100 text-blue-700 dark:bg-blue-500/20 dark:text-blue-300' },
    { id: 'c3', name: 'David Kim', initials: 'DK', color: 'bg-orange-100 text-orange-700 dark:bg-orange-500/20 dark:text-orange-300' },
  ];

  swapRequests = signal<SwapRequest[]>([]);
  upcomingShifts = signal<Shift[]>([]);
  conciergeLogs = signal<LogEntry[]>([]);

  ngOnInit() {
    // Start Live Clock
    const timerId = setInterval(() => {
      this.now.set(new Date());
    }, 1000);
    
    this.destroyRef.onDestroy(() => clearInterval(timerId));

    // Initialize Dynamic Data Relative to Real Today
    const todayStr = this.getLocalDateStr(0);
    const yesterdayStr = this.getLocalDateStr(-1);
    const twoDaysAgoStr = this.getLocalDateStr(-2);
    
    const mockShifts: Shift[] = [
      { 
        id: '1', day: 'Today', date: this.getShortDateStr(0), fullDate: todayStr, time: '14:00 - 22:00', role: 'Front Desk', location: 'Main Lobby', isToday: true, color: 'indigo',
        tasks: [
          { id: 't1-1', desc: 'Process afternoon mail delivery', completed: true },
          { id: 't1-2', desc: 'Test lobby fire panel', completed: false },
          { id: 't1-3', desc: 'Log out morning vendors', completed: false }
        ],
        notes: 'Expect a large furniture delivery for Apt 4B around 16:00. Ensure elevator pads are up.'
      },
      { 
        id: '2', day: 'Tomorrow', date: this.getShortDateStr(1), fullDate: this.getLocalDateStr(1), time: '14:00 - 22:00', role: 'Patrol', location: 'Building Perimeter', isToday: false, color: 'amber',
        tasks: [
          { id: 't2-1', desc: 'Inspect all stairwells (A & B)', completed: false },
          { id: 't2-2', desc: 'Verify basement door locks', completed: false },
          { id: 't2-3', desc: 'Check garage gate sensors', completed: false }
        ],
        notes: 'HVAC maintenance crew will be working in the East Wing until 18:00.'
      },
      { 
        id: '3', day: this.getDayName(2), date: this.getShortDateStr(2), fullDate: this.getLocalDateStr(2), time: '06:00 - 14:00', role: 'Loading Dock', location: 'Service Entrance', isToday: false, color: 'emerald',
        tasks: [
          { id: 't3-1', desc: 'Manage moving trucks', completed: false },
          { id: 't3-2', desc: 'Clear recycling bins', completed: false },
          { id: 't3-3', desc: 'Sweep loading ramp', completed: false }
        ],
        notes: 'Two heavy move-ins scheduled today. Keep the dock clear of unassigned vehicles.'
      },
      { 
        id: '4', day: this.getDayName(5), date: this.getShortDateStr(5), fullDate: this.getLocalDateStr(5), time: '22:00 - 06:00', role: 'Night Audit', location: 'Main Lobby', isToday: false, color: 'purple',
        tasks: [
          { id: 't4-1', desc: 'Complete daily activity report', completed: false },
          { id: 't4-2', desc: 'Lock secondary entrances', completed: false }
        ],
        notes: 'Quiet shift anticipated.'
      }
    ];

    this.upcomingShifts.set(mockShifts);

    // Build the interactive 14-day calendar
    const calendar: WeekDay[] = [];
    for (let i = 0; i < 14; i++) {
       const fullDate = this.getLocalDateStr(i);
       const d = new Date(); d.setDate(d.getDate() + i);
       calendar.push({
           fullDate,
           dayName: d.toLocaleDateString('en-US', { weekday: 'short' }),
           dayNum: d.getDate().toString(),
           isToday: i === 0,
           hasShift: mockShifts.some(s => s.fullDate === fullDate)
       });
    }
    this.weekCalendar.set(calendar);
    this.selectedScheduleDate.set(todayStr); // Default to today

    this.conciergeLogs.set([
      { id: '101', type: 'package', title: 'Amazon Delivery (3 boxes)', subtitle: 'Apt 402 - Smith', time: '14:15', date: todayStr, status: 'pending' },
      { id: '102', type: 'visitor', title: 'Plumber - RotoRooter', subtitle: 'Apt 810 - Leak check', time: '13:50', date: todayStr, status: 'active' },
      { id: '103', type: 'request', title: 'Resident locked out', subtitle: 'Apt 205 - Needs spare key', time: '12:30', date: todayStr, status: 'completed' },
      { id: '104', type: 'maintenance', title: 'HVAC Repair', subtitle: 'Lobby AC unit servicing', time: '11:00', date: yesterdayStr, status: 'active' },
      { id: '105', type: 'incident', title: 'Spill in Hallway', subtitle: '3rd Floor near elevator', time: '10:15', date: twoDaysAgoStr, status: 'completed' },
    ]);

    this.swapRequests.set([
      {
        id: 'sr1', type: 'incoming', colleague: this.colleagues[0], status: 'pending',
        shift: { id: 's99', day: this.getDayName(3), date: this.getShortDateStr(3), fullDate: this.getLocalDateStr(3), time: '14:00 - 22:00', role: 'Front Desk', location: 'Main Lobby', isToday: false, color: 'indigo', tasks: [], notes: 'Family emergency, really need this covered!' }
      }
    ]);
  }

  // Helpers for relative mock data
  private getLocalDateStr(offsetDays: number): string {
    const d = new Date();
    d.setDate(d.getDate() + offsetDays);
    const offset = d.getTimezoneOffset();
    const local = new Date(d.getTime() - (offset*60*1000));
    return local.toISOString().split('T')[0];
  }
  
  private getShortDateStr(offsetDays: number): string {
    const d = new Date();
    d.setDate(d.getDate() + offsetDays);
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return `${months[d.getMonth()]} ${d.getDate()}`;
  }

  private getDayName(offsetDays: number): string {
    const d = new Date();
    d.setDate(d.getDate() + offsetDays);
    return d.toLocaleDateString('en-US', { weekday: 'long' });
  }

  formatDisplayDate(dateStr: string): string {
    if (!dateStr) return 'Select Date';
    // Append T00:00:00 to prevent timezone shifting backwards
    const d = new Date(dateStr + 'T00:00:00');
    if (isNaN(d.getTime())) return dateStr;
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  }

  formatDisplayTime(timeStr: string): string {
    if (!timeStr) return 'Select Time';
    const parts = timeStr.split(':');
    if (parts.length < 2) return timeStr;
    const hh = parseInt(parts[0], 10);
    const mm = parts[1];
    const ampm = hh >= 12 ? 'PM' : 'AM';
    const h12 = hh % 12 || 12;
    return `${h12}:${mm} ${ampm}`;
  }
  
  openNativePicker(event: Event) {
    try {
      const input = event.target as HTMLInputElement;
      // Explicitly trigger the native date/time picker popup
      if (typeof input.showPicker === 'function') {
        input.showPicker();
      }
    } catch (e) {
      // Fallback natively to click
    }
  }

  pendingIncomingSwapsCount = computed(() => this.swapRequests().filter(r => r.type === 'incoming' && r.status === 'pending').length);
  outgoingSwapsCount = computed(() => this.swapRequests().filter(r => r.type === 'outgoing').length);

  safetyProtocols = signal<Protocol[]>([
    { id: 'p1', title: 'Fire Alarm Triggered', category: 'Emergency', description: 'Ensure elevators are grounded. Direct residents to nearest stairwell. Check fire panel in lobby for zone location.', isFavorite: true },
    { id: 'p2', title: 'Medical Emergency', category: 'Emergency', description: 'Call 911 immediately. Retrieve AED from desk. Clear path for EMS.' },
    { id: 'p3', title: 'Power Outage', category: 'Facility', description: 'Verify generator status. Use flashlights. Patrol stairwells to assist residents.' },
    { id: 'p4', title: 'Suspicious Package', category: 'Security', description: 'Do not touch. Evacuate immediate area and call authorities. Check surveillance footage.' },
    { id: 'p5', title: 'Noise Complaint', category: 'Resident', description: 'Contact resident and issue a polite warning. Log incident in the daily report.' },
    { id: 'p6', title: 'Water Leak / Flooding', category: 'Facility', description: 'Locate main water shut-off valve for the affected zone. Contact emergency plumber immediately.' },
  ]);

  buildingSystems = signal<BuildingSystem[]>([
    { id: 'sys1', name: 'Elevator Bank A', status: 'operational', iconType: 'elevator' },
    { id: 'sys2', name: 'South Garage Gate', status: 'warning', iconType: 'garage' },
    { id: 'sys3', name: 'Main HVAC Unit', status: 'operational', iconType: 'hvac' },
    { id: 'sys4', name: 'Fire Panel', status: 'error', iconType: 'fire' }
  ]);

  cameraFeeds = signal<CameraFeed[]>([
    { id: 'cam1', name: 'Main Lobby', status: 'live', imgUrl: 'https://picsum.photos/seed/lobby1/400/225' },
    { id: 'cam2', name: 'Loading Dock', status: 'live', imgUrl: 'https://picsum.photos/seed/dock2/400/225' },
    { id: 'cam3', name: 'Garage Level P1', status: 'live', imgUrl: 'https://picsum.photos/seed/garage3/400/225' },
    { id: 'cam4', name: 'East Stairwell', status: 'offline', imgUrl: '' },
    { id: 'cam5', name: 'Roof Access', status: 'live', imgUrl: 'https://picsum.photos/seed/roof5/400/225' },
    { id: 'cam6', name: 'Pool Deck', status: 'recording', imgUrl: 'https://picsum.photos/seed/pool6/400/225' }
  ]);

  protocolCategories = computed(() => {
    const categories = new Set(this.safetyProtocols().map(p => p.category));
    return ['All', 'Favorites', ...Array.from(categories)];
  });

  filteredProtocols = computed(() => {
    let protocols = this.safetyProtocols();
    const query = this.searchQuery().toLowerCase().trim();
    const category = this.selectedCategory();

    if (category === 'Favorites') {
      protocols = protocols.filter(p => p.isFavorite);
    } else if (category !== 'All') {
      protocols = protocols.filter(p => p.category === category);
    }

    if (query) {
      protocols = protocols.filter(p => 
        p.title.toLowerCase().includes(query) || 
        p.description.toLowerCase().includes(query)
      );
    }

    if (category === 'All' && !query) {
      protocols = [...protocols].sort((a, b) => (b.isFavorite ? 1 : 0) - (a.isFavorite ? 1 : 0));
    }

    return protocols;
  });

  filteredConciergeLogs = computed(() => {
    let logs = this.conciergeLogs();
    const query = this.logSearchQuery().toLowerCase().trim();
    const type = this.logTypeFilter();
    const dateF = this.logDateFilter();
    const statusF = this.logStatusFilter();
    const customStart = this.customDateStart();
    const customEnd = this.customDateEnd();
    
    const today = this.getLocalDateStr(0);
    const yesterday = this.getLocalDateStr(-1);
    const sevenDaysAgo = this.getLocalDateStr(-7);

    if (statusF !== 'All') logs = logs.filter(l => l.status === statusF);
    if (type !== 'All') logs = logs.filter(l => l.type === type);
    if (query) {
      logs = logs.filter(l => l.title.toLowerCase().includes(query) || l.subtitle.toLowerCase().includes(query));
    }

    if (dateF === 'Today') {
      logs = logs.filter(l => l.date === today);
    } else if (dateF === 'Last 24 Hours') {
      logs = logs.filter(l => l.date === today || l.date === yesterday);
    } else if (dateF === 'Past 7 Days') {
      logs = logs.filter(l => l.date >= sevenDaysAgo && l.date <= today);
    } else if (dateF === 'Custom Range') {
      logs = logs.filter(l => {
        const afterStart = !customStart || l.date >= customStart;
        const beforeEnd = !customEnd || l.date <= customEnd;
        return afterStart && beforeEnd;
      });
    }

    return logs;
  });

  filteredUpcomingShifts = computed(() => {
    return this.upcomingShifts().filter(s => s.fullDate === this.selectedScheduleDate());
  });

  pendingTasksCount = computed(() => this.conciergeLogs().filter(log => log.status === 'pending').length);
  activeVisitorsCount = computed(() => this.conciergeLogs().filter(log => log.type === 'visitor' && log.status === 'active').length);
  nextShift = computed(() => this.upcomingShifts().find(s => s.isToday) || this.upcomingShifts()[0]);
  
  clockInDuration = computed(() => {
     if (!this.isClockedIn() || !this.clockInTime()) return '00:00:00';
     const diffMs = this.now().getTime() - this.clockInTime()!.getTime();
     const hours = Math.floor(diffMs / 3600000);
     const mins = Math.floor((diffMs % 3600000) / 60000);
     const secs = Math.floor((diffMs % 60000) / 1000);
     return `${hours.toString().padStart(2, '0')}:${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  });

  toggleTheme() { this.isDarkMode.set(!this.isDarkMode()); }
  toggleSetting(setting: 'push' | 'critical' | 'haptic') {
     if (setting === 'push') this.pushNotifications.set(!this.pushNotifications());
     if (setting === 'critical') this.criticalAlerts.set(!this.criticalAlerts());
     if (setting === 'haptic') this.hapticFeedback.set(!this.hapticFeedback());
  }

  openSettings() { this.isSettingsOpen.set(true); }
  closeSettings() { this.isSettingsOpen.set(false); }

  setView(view: ViewType) { this.currentView.set(view); }
  
  // Interactive Building Systems Fixer
  resolveSystemIssue(sysId: string) {
    this.buildingSystems.update(systems => systems.map(s => {
      if (s.id === sysId && s.status !== 'operational') {
        // Automatically creates a maintenance log when fixing a broken system
        this.submitNewLog(`${s.name} Reset`, 'System cleared and reset manually', 'maintenance', undefined, undefined, 'completed');
        return { ...s, status: 'operational' };
      }
      return s;
    }));
  }

  // SOS Automation
  triggerSos() { this.sosState.set('confirming'); }
  cancelSosConfirmation() { this.sosState.set('idle'); }
  
  activateSos() { 
    this.sosState.set('active'); 
    // Auto-log the critical incident
    this.submitNewLog('EMERGENCY SOS TRIGGERED', 'System-wide alert broadcasted to available units.', 'incident');
  }
  
  resolveSos() { 
    this.sosState.set('idle'); 
    // Mark the SOS log as completed automatically
    this.conciergeLogs.update(logs => logs.map(l => 
       l.title === 'EMERGENCY SOS TRIGGERED' && l.status !== 'completed' ? { ...l, status: 'completed' } : l
    ));
  }
  
  // Quick Actions & Logs
  openAddLog(type: LogEntry['type'] = 'visitor') {
    this.defaultLogType.set(type);
    
    // Set default date to today and time to current time
    this.newLogDate.set(this.getLocalDateStr(0));
    this.newLogTime.set(this.now().toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' })); // en-GB forces 24hr format
    
    this.isAddLogOpen.set(true);
    if (this.currentView() !== 'concierge') {
      this.setView('concierge');
    }
  }
  
  closeAddLog() { this.isAddLogOpen.set(false); }

  submitNewLog(title: string, subtitle: string, type: string, customDate?: string, customTime?: string, overrideStatus?: LogEntry['status']) {
    if (!title.trim()) return;
    
    // Fallbacks if no date/time explicitly passed
    const dateStr = customDate || this.getLocalDateStr(0);
    const timeStr = customTime || this.now().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

    let calculatedStatus: LogEntry['status'] = (type === 'visitor' || type === 'maintenance') ? 'active' : 'pending';
    if (overrideStatus) calculatedStatus = overrideStatus;

    const newEntry: LogEntry = {
       id: `log_${Date.now()}`,
       type: type as LogEntry['type'],
       title: title.trim(),
       subtitle: subtitle.trim() || 'No additional details provided',
       time: timeStr, 
       date: dateStr, 
       status: calculatedStatus
    };
    this.conciergeLogs.update(logs => [newEntry, ...logs]);
    this.closeAddLog();
  }

  toggleClockIn() {
     if (this.isClockedIn()) {
        this.isClockedIn.set(false);
        this.clockInTime.set(null);
     } else {
        this.isClockedIn.set(true);
        this.clockInTime.set(new Date());
     }
  }
  
  selectScheduleDate(dateStr: string) {
    this.selectedScheduleDate.set(dateStr);
  }

  openShiftDetails(shift: Shift) { this.selectedShiftId.set(shift.id); }
  closeShiftDetails() { this.selectedShiftId.set(null); }

  updateShiftColor(shiftId: string, color: string) {
    this.upcomingShifts.update(shifts => shifts.map(s => s.id === shiftId ? { ...s, color } : s));
  }

  getShiftCardClass(shift: Shift): string {
    const base = "bg-slate-100 dark:bg-slate-800/80 rounded-[16px] p-4 flex items-center gap-4 cursor-pointer active:scale-[0.98] transition-all border-l-[6px] border-y-0 border-r-0 ";
    const themes: Record<string, string> = {
       indigo: "border-l-indigo-500 dark:border-l-indigo-400",
       emerald: "border-l-emerald-500 dark:border-l-emerald-400",
       amber: "border-l-amber-500 dark:border-l-amber-400",
       rose: "border-l-rose-500 dark:border-l-rose-400",
       purple: "border-l-purple-500 dark:border-l-purple-400",
       slate: "border-l-slate-400 dark:border-l-slate-500",
    };
    return base + (themes[shift.color || 'slate'] || themes['slate']);
  }

  getRoleTextClass(shift: Shift): string {
    const themes: Record<string, string> = {
       indigo: "text-indigo-700 dark:text-indigo-400",
       emerald: "text-emerald-700 dark:text-emerald-400",
       amber: "text-amber-700 dark:text-amber-400",
       rose: "text-rose-700 dark:text-rose-400",
       purple: "text-purple-700 dark:text-purple-400",
       slate: "text-slate-700 dark:text-slate-300",
    };
    return "font-bold " + (themes[shift.color || 'slate'] || themes['slate']);
  }

  getColorSelectorClass(color: string, isSelected: boolean): string {
    const bgThemes: Record<string, string> = {
       indigo: "bg-indigo-500 border border-indigo-600 dark:border-indigo-400",
       emerald: "bg-emerald-500 border border-emerald-600 dark:border-emerald-400",
       amber: "bg-amber-500 border border-amber-600 dark:border-amber-400",
       rose: "bg-rose-500 border border-rose-600 dark:border-rose-400",
       purple: "bg-purple-500 border border-purple-600 dark:border-purple-400",
       slate: "bg-slate-500 border border-slate-600 dark:border-slate-400",
    };
    let str = bgThemes[color] || bgThemes['slate'];
    if (isSelected) str += " ring-2 ring-offset-2 ring-slate-400 dark:ring-slate-300 dark:ring-offset-slate-800 scale-110";
    else str += " hover:scale-110 opacity-70 hover:opacity-100";
    return str;
  }

  markLogCompleted(id: string) {
    this.conciergeLogs.update(logs => logs.map(log => log.id === id ? { ...log, status: 'completed' } : log));
  }

  updateSearchQuery(event: Event) { this.searchQuery.set((event.target as HTMLInputElement).value); }
  selectCategory(category: string) { this.selectedCategory.set(category); }
  updateLogSearchQuery(event: Event) { this.logSearchQuery.set((event.target as HTMLInputElement).value); }
  updateLogDateFilter(event: Event) { this.logDateFilter.set((event.target as HTMLSelectElement).value); }
  updateLogStatusFilter(event: Event) { this.logStatusFilter.set((event.target as HTMLSelectElement).value); }
  
  updateNewLogDate(event: Event) { this.newLogDate.set((event.target as HTMLInputElement).value); }
  updateNewLogTime(event: Event) { this.newLogTime.set((event.target as HTMLInputElement).value); }

  updateCustomDate(type: 'start' | 'end', event: Event) {
    const input = event.target as HTMLInputElement;
    if (type === 'start') this.customDateStart.set(input.value);
    if (type === 'end') this.customDateEnd.set(input.value);
  }

  formatLogDate(isoDate: string): string {
    if (isoDate === this.getLocalDateStr(0)) return 'Today';
    if (isoDate === this.getLocalDateStr(-1)) return 'Yesterday';
    const parts = isoDate.split('-');
    if (parts.length !== 3) return isoDate;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return `${months[parseInt(parts[1], 10) - 1]} ${parseInt(parts[2], 10)}`;
  }

  toggleProtocolFavorite(id: string) {
    this.safetyProtocols.update(protocols => 
      protocols.map(p => p.id === id ? { ...p, isFavorite: !p.isFavorite } : p)
    );
  }

  addTask(shiftId: string, taskDesc: string) {
    if (!taskDesc.trim()) return;
    this.upcomingShifts.update(shifts => shifts.map(s => {
      if (s.id === shiftId) {
        const newTask: ShiftTask = { id: `t_${Date.now()}`, desc: taskDesc.trim(), completed: false };
        return { ...s, tasks: [...(s.tasks || []), newTask] };
      }
      return s;
    }));
  }

  removeTask(shiftId: string, taskId: string) {
    this.upcomingShifts.update(shifts => shifts.map(s => {
      if (s.id === shiftId) {
        return { ...s, tasks: (s.tasks || []).filter(t => t.id !== taskId) };
      }
      return s;
    }));
  }

  toggleTaskCompletion(shiftId: string, taskId: string) {
    this.upcomingShifts.update(shifts => shifts.map(s => {
      if (s.id === shiftId) {
        return {
          ...s,
          tasks: (s.tasks || []).map(t => t.id === taskId ? { ...t, completed: !t.completed } : t)
        };
      }
      return s;
    }));
  }

  updateNotes(shiftId: string, event: Event) {
    const notes = (event.target as HTMLTextAreaElement).value;
    this.upcomingShifts.update(shifts => shifts.map(s => {
      if (s.id === shiftId) {
        return { ...s, notes };
      }
      return s;
    }));
  }

  openSwapModal(shiftId: string) {
    this.activeSwapModalShiftId.set(shiftId);
    this.selectedColleagueIdForSwap.set(null);
  }

  closeSwapModal() { this.activeSwapModalShiftId.set(null); }
  selectColleagueForSwap(id: string) { this.selectedColleagueIdForSwap.set(id); }

  submitSwapRequest() {
    const shiftId = this.activeSwapModalShiftId();
    const collId = this.selectedColleagueIdForSwap();
    if (!shiftId || !collId) return;

    const shift = this.upcomingShifts().find(s => s.id === shiftId);
    const colleague = this.colleagues.find(c => c.id === collId);

    if (shift && colleague) {
      this.swapRequests.update(reqs => [
        { id: 'sr_' + Date.now(), type: 'outgoing', colleague, shift, status: 'pending' },
        ...reqs
      ]);
    }
    
    this.closeSwapModal();
    this.closeShiftDetails();
    this.shiftsTab.set('board'); 
  }

  respondToSwap(requestId: string, response: 'approved' | 'declined') {
    this.swapRequests.update(reqs => reqs.map(r => {
      if (r.id === requestId) {
        if (response === 'approved' && r.type === 'incoming') {
           this.upcomingShifts.update(shifts => {
              // ensure we don't add duplicate shifts
              if (shifts.some(s => s.id === r.shift.id)) return shifts;
              // update hasShift flag in calendar
              this.weekCalendar.update(cal => cal.map(day => day.fullDate === r.shift.fullDate ? {...day, hasShift: true} : day));
              return [...shifts, r.shift];
           });
        }
        return { ...r, status: response };
      }
      return r;
    }));
  }

  cancelSwapRequest(requestId: string) {
     this.swapRequests.update(reqs => reqs.filter(r => r.id !== requestId));
  }
}
