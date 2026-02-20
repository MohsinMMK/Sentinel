import { TestBed } from '@angular/core/testing';
import { provideZonelessChangeDetection } from '@angular/core';
import { AppComponent } from './app.component';

describe('AppComponent', () => {
  let component: AppComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [AppComponent],
      providers: [provideZonelessChangeDetection()],
    }).compileComponents();

    const fixture = TestBed.createComponent(AppComponent);
    component = fixture.componentInstance;
    fixture.detectChanges(); // triggers ngOnInit and initializes mock data
  });

  it('should create the component', () => {
    expect(component).toBeTruthy();
  });

  describe('greeting', () => {
    it('should return "morning" before noon', () => {
      const morning = new Date(2026, 1, 20, 9, 0, 0);
      component.now.set(morning);
      expect(component.greeting()).toBe('morning');
    });

    it('should return "afternoon" between noon and 6pm', () => {
      const afternoon = new Date(2026, 1, 20, 14, 0, 0);
      component.now.set(afternoon);
      expect(component.greeting()).toBe('afternoon');
    });

    it('should return "evening" after 6pm', () => {
      const evening = new Date(2026, 1, 20, 20, 0, 0);
      component.now.set(evening);
      expect(component.greeting()).toBe('evening');
    });
  });

  describe('formatDisplayDate', () => {
    it('should format a valid ISO date string', () => {
      expect(component.formatDisplayDate('2026-02-20')).toBe('Feb 20, 2026');
    });

    it('should return "Select Date" for empty string', () => {
      expect(component.formatDisplayDate('')).toBe('Select Date');
    });

    it('should return the raw string for an invalid date', () => {
      expect(component.formatDisplayDate('not-a-date')).toBe('not-a-date');
    });
  });

  describe('formatDisplayTime', () => {
    it('should format 24h time to 12h format', () => {
      expect(component.formatDisplayTime('14:30')).toBe('2:30 PM');
    });

    it('should handle midnight (00:00)', () => {
      expect(component.formatDisplayTime('00:00')).toBe('12:00 AM');
    });

    it('should handle noon (12:00)', () => {
      expect(component.formatDisplayTime('12:00')).toBe('12:00 PM');
    });

    it('should return "Select Time" for empty string', () => {
      expect(component.formatDisplayTime('')).toBe('Select Time');
    });
  });

  describe('theme toggle', () => {
    it('should start with dark mode off', () => {
      expect(component.isDarkMode()).toBe(false);
    });

    it('should toggle dark mode on', () => {
      component.toggleTheme();
      expect(component.isDarkMode()).toBe(true);
    });

    it('should toggle dark mode back off', () => {
      component.toggleTheme();
      component.toggleTheme();
      expect(component.isDarkMode()).toBe(false);
    });
  });

  describe('settings toggle', () => {
    it('should toggle push notifications', () => {
      expect(component.pushNotifications()).toBe(true);
      component.toggleSetting('push');
      expect(component.pushNotifications()).toBe(false);
    });

    it('should toggle critical alerts', () => {
      expect(component.criticalAlerts()).toBe(true);
      component.toggleSetting('critical');
      expect(component.criticalAlerts()).toBe(false);
    });

    it('should toggle haptic feedback', () => {
      expect(component.hapticFeedback()).toBe(true);
      component.toggleSetting('haptic');
      expect(component.hapticFeedback()).toBe(false);
    });
  });

  describe('clock in/out', () => {
    it('should start clocked out', () => {
      expect(component.isClockedIn()).toBe(false);
      expect(component.clockInTime()).toBeNull();
    });

    it('should clock in', () => {
      component.toggleClockIn();
      expect(component.isClockedIn()).toBe(true);
      expect(component.clockInTime()).toBeInstanceOf(Date);
    });

    it('should clock out', () => {
      component.toggleClockIn();
      component.toggleClockIn();
      expect(component.isClockedIn()).toBe(false);
      expect(component.clockInTime()).toBeNull();
    });

    it('should compute clock in duration as 00:00:00 when not clocked in', () => {
      expect(component.clockInDuration()).toBe('00:00:00');
    });
  });

  describe('view navigation', () => {
    it('should default to dashboard view', () => {
      expect(component.currentView()).toBe('dashboard');
    });

    it('should switch views', () => {
      component.setView('shifts');
      expect(component.currentView()).toBe('shifts');

      component.setView('concierge');
      expect(component.currentView()).toBe('concierge');

      component.setView('safety');
      expect(component.currentView()).toBe('safety');
    });
  });

  describe('SOS state machine', () => {
    it('should start in idle state', () => {
      expect(component.sosState()).toBe('idle');
    });

    it('should transition to confirming on trigger', () => {
      component.triggerSos();
      expect(component.sosState()).toBe('confirming');
    });

    it('should return to idle on cancel', () => {
      component.triggerSos();
      component.cancelSosConfirmation();
      expect(component.sosState()).toBe('idle');
    });

    it('should transition to active on activation', () => {
      component.triggerSos();
      component.activateSos();
      expect(component.sosState()).toBe('active');
    });

    it('should return to idle on resolve', () => {
      component.triggerSos();
      component.activateSos();
      component.resolveSos();
      expect(component.sosState()).toBe('idle');
    });

    it('should create an incident log when SOS is activated', () => {
      const logsBefore = component.conciergeLogs().length;
      component.triggerSos();
      component.activateSos();
      const logsAfter = component.conciergeLogs().length;
      expect(logsAfter).toBe(logsBefore + 1);
      expect(component.conciergeLogs()[0].title).toBe('EMERGENCY SOS TRIGGERED');
      expect(component.conciergeLogs()[0].type).toBe('incident');
    });
  });

  describe('concierge logs', () => {
    it('should have initial log entries after init', () => {
      expect(component.conciergeLogs().length).toBeGreaterThan(0);
    });

    it('should add a new log entry', () => {
      const initialCount = component.conciergeLogs().length;
      component.submitNewLog('Test Package', 'Apt 100', 'package');
      expect(component.conciergeLogs().length).toBe(initialCount + 1);
      expect(component.conciergeLogs()[0].title).toBe('Test Package');
    });

    it('should not add a log with empty title', () => {
      const initialCount = component.conciergeLogs().length;
      component.submitNewLog('   ', 'test', 'visitor');
      expect(component.conciergeLogs().length).toBe(initialCount);
    });

    it('should mark a log as completed', () => {
      const logId = component.conciergeLogs()[0].id;
      component.markLogCompleted(logId);
      const log = component.conciergeLogs().find(l => l.id === logId);
      expect(log?.status).toBe('completed');
    });

    it('should set default subtitle when empty', () => {
      component.submitNewLog('Test', '', 'visitor');
      expect(component.conciergeLogs()[0].subtitle).toBe('No additional details provided');
    });
  });

  describe('computed log counts', () => {
    it('should compute pending tasks count', () => {
      const pendingCount = component.conciergeLogs().filter(l => l.status === 'pending').length;
      expect(component.pendingTasksCount()).toBe(pendingCount);
    });

    it('should compute active visitors count', () => {
      const activeVisitors = component.conciergeLogs().filter(
        l => l.type === 'visitor' && l.status === 'active'
      ).length;
      expect(component.activeVisitorsCount()).toBe(activeVisitors);
    });
  });

  describe('safety protocols', () => {
    it('should have initial protocols', () => {
      expect(component.safetyProtocols().length).toBeGreaterThan(0);
    });

    it('should toggle protocol favorite', () => {
      const protocol = component.safetyProtocols()[0];
      const wasFavorite = protocol.isFavorite;
      component.toggleProtocolFavorite(protocol.id);
      const updated = component.safetyProtocols().find(p => p.id === protocol.id);
      expect(updated?.isFavorite).toBe(!wasFavorite);
    });

    it('should compute protocol categories', () => {
      const categories = component.protocolCategories();
      expect(categories).toContain('All');
      expect(categories).toContain('Favorites');
      expect(categories.length).toBeGreaterThan(2);
    });

    it('should filter protocols by category', () => {
      component.selectedCategory.set('Emergency');
      const filtered = component.filteredProtocols();
      expect(filtered.every(p => p.category === 'Emergency')).toBe(true);
    });

    it('should filter protocols by search query', () => {
      component.searchQuery.set('fire');
      const filtered = component.filteredProtocols();
      expect(filtered.length).toBeGreaterThan(0);
      expect(
        filtered.every(
          p => p.title.toLowerCase().includes('fire') || p.description.toLowerCase().includes('fire')
        )
      ).toBe(true);
    });

    it('should filter favorites', () => {
      component.selectedCategory.set('Favorites');
      const filtered = component.filteredProtocols();
      expect(filtered.every(p => p.isFavorite)).toBe(true);
    });
  });

  describe('shift management', () => {
    it('should have initial shifts after init', () => {
      expect(component.upcomingShifts().length).toBeGreaterThan(0);
    });

    it('should select and deselect a shift', () => {
      const shift = component.upcomingShifts()[0];
      component.openShiftDetails(shift);
      expect(component.selectedShiftId()).toBe(shift.id);
      expect(component.selectedShift()).toBeTruthy();

      component.closeShiftDetails();
      expect(component.selectedShiftId()).toBeNull();
    });

    it('should update shift color', () => {
      const shift = component.upcomingShifts()[0];
      component.updateShiftColor(shift.id, 'rose');
      const updated = component.upcomingShifts().find(s => s.id === shift.id);
      expect(updated?.color).toBe('rose');
    });

    it('should add a task to a shift', () => {
      const shift = component.upcomingShifts()[0];
      const initialTaskCount = shift.tasks?.length ?? 0;
      component.addTask(shift.id, 'New test task');
      const updated = component.upcomingShifts().find(s => s.id === shift.id);
      expect(updated?.tasks?.length).toBe(initialTaskCount + 1);
      expect(updated?.tasks?.at(-1)?.desc).toBe('New test task');
    });

    it('should not add a task with empty description', () => {
      const shift = component.upcomingShifts()[0];
      const initialTaskCount = shift.tasks?.length ?? 0;
      component.addTask(shift.id, '   ');
      const updated = component.upcomingShifts().find(s => s.id === shift.id);
      expect(updated?.tasks?.length).toBe(initialTaskCount);
    });

    it('should toggle task completion', () => {
      const shift = component.upcomingShifts()[0];
      const task = shift.tasks![0];
      const wasCompleted = task.completed;
      component.toggleTaskCompletion(shift.id, task.id);
      const updated = component.upcomingShifts().find(s => s.id === shift.id);
      const updatedTask = updated?.tasks?.find(t => t.id === task.id);
      expect(updatedTask?.completed).toBe(!wasCompleted);
    });

    it('should remove a task from a shift', () => {
      const shift = component.upcomingShifts()[0];
      const task = shift.tasks![0];
      const initialTaskCount = shift.tasks!.length;
      component.removeTask(shift.id, task.id);
      const updated = component.upcomingShifts().find(s => s.id === shift.id);
      expect(updated?.tasks?.length).toBe(initialTaskCount - 1);
    });
  });

  describe('swap requests', () => {
    it('should have initial swap requests', () => {
      expect(component.swapRequests().length).toBeGreaterThan(0);
    });

    it('should compute pending incoming swap count', () => {
      const count = component.swapRequests().filter(
        r => r.type === 'incoming' && r.status === 'pending'
      ).length;
      expect(component.pendingIncomingSwapsCount()).toBe(count);
    });

    it('should submit an outgoing swap request', () => {
      const shift = component.upcomingShifts()[0];
      const colleague = component.colleagues[0];
      component.openSwapModal(shift.id);
      component.selectColleagueForSwap(colleague.id);
      const initialCount = component.swapRequests().length;
      component.submitSwapRequest();
      expect(component.swapRequests().length).toBe(initialCount + 1);
      expect(component.swapRequests()[0].type).toBe('outgoing');
    });

    it('should cancel a swap request', () => {
      const requestId = component.swapRequests()[0].id;
      const initialCount = component.swapRequests().length;
      component.cancelSwapRequest(requestId);
      expect(component.swapRequests().length).toBe(initialCount - 1);
    });

    it('should approve an incoming swap', () => {
      const request = component.swapRequests().find(r => r.type === 'incoming' && r.status === 'pending');
      if (request) {
        component.respondToSwap(request.id, 'approved');
        const updated = component.swapRequests().find(r => r.id === request.id);
        expect(updated?.status).toBe('approved');
      }
    });

    it('should decline an incoming swap', () => {
      // Reset swap requests to get a fresh pending incoming one
      const incomingRequest = component.swapRequests().find(r => r.type === 'incoming');
      if (incomingRequest) {
        component.respondToSwap(incomingRequest.id, 'declined');
        const updated = component.swapRequests().find(r => r.id === incomingRequest.id);
        expect(updated?.status).toBe('declined');
      }
    });
  });

  describe('building systems', () => {
    it('should have initial building systems', () => {
      expect(component.buildingSystems().length).toBe(4);
    });

    it('should resolve a system issue and set status to operational', () => {
      const warningSystem = component.buildingSystems().find(s => s.status === 'warning');
      expect(warningSystem).toBeTruthy();
      component.resolveSystemIssue(warningSystem!.id);
      const updated = component.buildingSystems().find(s => s.id === warningSystem!.id);
      expect(updated?.status).toBe('operational');
    });

    it('should create a maintenance log when resolving a system issue', () => {
      const errorSystem = component.buildingSystems().find(s => s.status === 'error');
      expect(errorSystem).toBeTruthy();
      const logsBefore = component.conciergeLogs().length;
      component.resolveSystemIssue(errorSystem!.id);
      expect(component.conciergeLogs().length).toBe(logsBefore + 1);
      expect(component.conciergeLogs()[0].type).toBe('maintenance');
    });
  });

  describe('settings panel', () => {
    it('should open and close settings', () => {
      expect(component.isSettingsOpen()).toBe(false);
      component.openSettings();
      expect(component.isSettingsOpen()).toBe(true);
      component.closeSettings();
      expect(component.isSettingsOpen()).toBe(false);
    });
  });

  describe('add log modal', () => {
    it('should open the add log modal and navigate to concierge view', () => {
      component.setView('dashboard');
      component.openAddLog('package');
      expect(component.isAddLogOpen()).toBe(true);
      expect(component.defaultLogType()).toBe('package');
      expect(component.currentView()).toBe('concierge');
    });

    it('should close the add log modal', () => {
      component.openAddLog();
      component.closeAddLog();
      expect(component.isAddLogOpen()).toBe(false);
    });
  });

  describe('shift card styling', () => {
    it('should return a class string with the correct border color', () => {
      const shift = { id: '1', day: 'Today', date: '01/01', fullDate: '2026-01-01', time: '9-5', role: 'Test', location: 'Lobby', isToday: true, color: 'indigo' };
      const classes = component.getShiftCardClass(shift);
      expect(classes).toContain('border-l-indigo-500');
    });

    it('should fall back to slate when no color specified', () => {
      const shift = { id: '1', day: 'Today', date: '01/01', fullDate: '2026-01-01', time: '9-5', role: 'Test', location: 'Lobby', isToday: true };
      const classes = component.getShiftCardClass(shift);
      expect(classes).toContain('border-l-slate-400');
    });
  });
});
