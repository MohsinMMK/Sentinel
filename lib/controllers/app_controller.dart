import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

enum ViewType { dashboard, shifts, concierge, safety }

enum SosState { idle, confirming, active }

enum SafetyTab { protocols, cameras }

enum ShiftsTab { schedule, board }

class AppController extends ChangeNotifier {
  final _supabase = SupabaseService();
  String? _currentUserId;

  // Live Time Engine
  DateTime _now = DateTime.now();
  DateTime get now => _now;
  
  Timer? _timer;

  // Theme & Settings State
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;
  
  bool _isSettingsOpen = false;
  bool get isSettingsOpen => _isSettingsOpen;
  
  bool _pushNotifications = true;
  bool get pushNotifications => _pushNotifications;
  
  bool _criticalAlerts = true;
  bool get criticalAlerts => _criticalAlerts;
  
  bool _hapticFeedback = true;
  bool get hapticFeedback => _hapticFeedback;

  // Navigation State
  ViewType _currentView = ViewType.dashboard;
  ViewType get currentView => _currentView;

  // SOS State
  SosState _sosState = SosState.idle;
  SosState get sosState => _sosState;

  // Clock In State
  bool _isClockedIn = false;
  bool get isClockedIn => _isClockedIn;
  
  DateTime? _clockInTime;
  DateTime? get clockInTime => _clockInTime;

  // Add Log State
  bool _isAddLogOpen = false;
  bool get isAddLogOpen => _isAddLogOpen;
  
  LogEntryType _defaultLogType = LogEntryType.visitor;
  LogEntryType get defaultLogType => _defaultLogType;

  // Selected Shift
  String? _selectedShiftId;
  String? get selectedShiftId => _selectedShiftId;
  
  Shift? get selectedShift {
    if (_selectedShiftId == null) return null;
    return _upcomingShifts.firstWhere(
      (s) => s.id == _selectedShiftId,
      orElse: () => _upcomingShifts.first,
    );
  }

  // Safety Tab
  SafetyTab _safetyTab = SafetyTab.protocols;
  SafetyTab get safetyTab => _safetyTab;

  // Protocols Filtering
  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  
  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  // Concierge Logs Filtering
  String _logSearchQuery = '';
  String get logSearchQuery => _logSearchQuery;
  
  String _logTypeFilter = 'All';
  String get logTypeFilter => _logTypeFilter;
  
  String _logDateFilter = 'Today';
  String get logDateFilter => _logDateFilter;
  
  String _logStatusFilter = 'All';
  String get logStatusFilter => _logStatusFilter;
  
  DateTime? _customDateStart;
  DateTime? get customDateStart => _customDateStart;
  
  DateTime? _customDateEnd;
  DateTime? get customDateEnd => _customDateEnd;

  final List<String> logTypes = ['All', 'package', 'visitor', 'maintenance', 'incident', 'request'];
  final List<String> shiftColors = ['indigo', 'emerald', 'amber', 'rose', 'purple', 'slate'];

  // User Info
  String _userName = "Alex Carter";
  String get userName => _userName;
  
  String _userRole = "Lead Concierge & Security";
  String get userRole => _userRole;

  // Shift Swapping State
  ShiftsTab _shiftsTab = ShiftsTab.schedule;
  ShiftsTab get shiftsTab => _shiftsTab;
  
  String? _activeSwapModalShiftId;
  String? get activeSwapModalShiftId => _activeSwapModalShiftId;
  
  String? _selectedColleagueIdForSwap;
  String? get selectedColleagueIdForSwap => _selectedColleagueIdForSwap;

  // Calendar State
  List<WeekDay> _weekCalendar = [];
  List<WeekDay> get weekCalendar => _weekCalendar;
  
  String _selectedScheduleDate = '';
  String get selectedScheduleDate => _selectedScheduleDate;

  // Data Lists
  List<Colleague> _colleagues = [];
  List<Colleague> get colleagues => _colleagues;

  List<SwapRequest> _swapRequests = [];
  List<SwapRequest> get swapRequests => _swapRequests;

  List<Shift> _upcomingShifts = [];
  List<Shift> get upcomingShifts => _upcomingShifts;

  List<LogEntry> _conciergeLogs = [];
  List<LogEntry> get conciergeLogs => _conciergeLogs;

  List<Protocol> _safetyProtocols = [];
  List<Protocol> get safetyProtocols => _safetyProtocols;

  List<BuildingSystem> _buildingSystems = [];
  List<BuildingSystem> get buildingSystems => _buildingSystems;

  List<CameraFeed> _cameraFeeds = [];
  List<CameraFeed> get cameraFeeds => _cameraFeeds;

  // Computed Properties
  String get currentTimeString {
    return DateFormat('h:mm a').format(_now);
  }

  String get greeting {
    final hour = _now.hour;
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }

  int get pendingIncomingSwapsCount {
    return _swapRequests.where((r) => r.type == SwapRequestType.incoming && r.status == SwapRequestStatus.pending).length;
  }

  int get outgoingSwapsCount {
    return _swapRequests.where((r) => r.type == SwapRequestType.outgoing).length;
  }

  List<String> get protocolCategories {
    final categories = _safetyProtocols.map((p) => p.category).toSet();
    return ['All', 'Favorites', ...categories];
  }

  List<Protocol> get filteredProtocols {
    var protocols = List<Protocol>.from(_safetyProtocols);
    final query = _searchQuery.toLowerCase().trim();

    if (_selectedCategory == 'Favorites') {
      protocols = protocols.where((p) => p.isFavorite).toList();
    } else if (_selectedCategory != 'All') {
      protocols = protocols.where((p) => p.category == _selectedCategory).toList();
    }

    if (query.isNotEmpty) {
      protocols = protocols.where((p) =>
        p.title.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query)
      ).toList();
    }

    if (_selectedCategory == 'All' && query.isEmpty) {
      protocols.sort((a, b) => (b.isFavorite ? 1 : 0) - (a.isFavorite ? 1 : 0));
    }

    return protocols;
  }

  List<LogEntry> get filteredConciergeLogs {
    var logs = List<LogEntry>.from(_conciergeLogs);
    final query = _logSearchQuery.toLowerCase().trim();

    if (_logStatusFilter != 'All') {
      logs = logs.where((l) => l.status.displayName == _logStatusFilter).toList();
    }
    
    if (_logTypeFilter != 'All') {
      logs = logs.where((l) => l.type.displayName == _logTypeFilter).toList();
    }
    
    if (query.isNotEmpty) {
      logs = logs.where((l) =>
        l.title.toLowerCase().contains(query) ||
        l.subtitle.toLowerCase().contains(query)
      ).toList();
    }

    final today = _getLocalDateStr(0);
    final yesterday = _getLocalDateStr(-1);
    final sevenDaysAgo = _getLocalDateStr(-7);

    switch (_logDateFilter) {
      case 'Today':
        logs = logs.where((l) => l.date == today).toList();
        break;
      case 'Last 24 Hours':
        logs = logs.where((l) => l.date == today || l.date == yesterday).toList();
        break;
      case 'Past 7 Days':
        logs = logs.where((l) => l.date.compareTo(sevenDaysAgo) >= 0 && l.date.compareTo(today) <= 0).toList();
        break;
      case 'Custom Range':
        if (_customDateStart != null) {
          final startStr = DateFormat('yyyy-MM-dd').format(_customDateStart!);
          logs = logs.where((l) => l.date.compareTo(startStr) >= 0).toList();
        }
        if (_customDateEnd != null) {
          final endStr = DateFormat('yyyy-MM-dd').format(_customDateEnd!);
          logs = logs.where((l) => l.date.compareTo(endStr) <= 0).toList();
        }
        break;
    }

    return logs;
  }

  List<Shift> get filteredUpcomingShifts {
    return _upcomingShifts.where((s) => s.fullDate == _selectedScheduleDate).toList();
  }

  int get pendingTasksCount {
    return _conciergeLogs.where((l) => l.status == LogEntryStatus.pending).length;
  }

  int get activeVisitorsCount {
    return _conciergeLogs.where((l) => l.type == LogEntryType.visitor && l.status == LogEntryStatus.active).length;
  }

  Shift? get nextShift {
    if (_upcomingShifts.isEmpty) return null;
    return _upcomingShifts.firstWhere(
      (s) => s.isToday,
      orElse: () => _upcomingShifts.first,
    );
  }

  String get clockInDuration {
    if (!_isClockedIn || _clockInTime == null) return '00:00:00';
    final diff = _now.difference(_clockInTime!);
    final hours = diff.inHours.toString().padLeft(2, '0');
    final mins = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }

  AppController() {
    _init();
  }

  void _init() {
    // Start Live Clock
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });

    // Build calendar
    _weekCalendar = [];
    for (int i = 0; i < 14; i++) {
      final fullDate = _getLocalDateStr(i);
      final d = DateTime.now().add(Duration(days: i));
      _weekCalendar.add(WeekDay(
        fullDate: fullDate,
        dayName: DateFormat('E').format(d).substring(0, 3),
        dayNum: d.day.toString(),
        isToday: i == 0,
        hasShift: false, // Will be updated when data loads
      ));
    }
    _selectedScheduleDate = _getLocalDateStr(0);
  }

  Future<void> initializeForUser(String userId) async {
    if (_currentUserId == userId) return; // Prevent double initialization
    _currentUserId = userId;
    
    // Fetch initial profile data
    try {
      final profileData = await _supabase.profiles.select().eq('id', userId).single();
      _userName = profileData['name'] as String;
      _userRole = profileData['role'] as String;
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }

    // Set up real-time stream listeners for logs and systems
    _supabase.conciergeLogs.stream(primaryKey: ['id']).order('timestamp', ascending: false).listen((data) {
      _handleLogsStream(data);
    });
    
    _supabase.buildingSystems.stream(primaryKey: ['id']).order('name').listen((data) {
      _handleSystemsStream(data);
    });

    _supabase.subscribeToTable('shifts', (payload) {
      _fetchShifts();
    });

    _supabase.subscribeToTable('swap_requests', (payload) {
      _fetchSwapRequests();
    });
    
    // Initial fetches for non-streamed data
    await Future.wait([
      _fetchColleagues(),
      _fetchShifts(),
      _fetchSwapRequests()
    ]);
  }

  Future<void> _fetchColleagues() async {
    try {
      final data = await _supabase.profiles.select().order('name');
      _colleagues = data.map((json) {
        final name = json['name'] as String;
        String initials = '';
        if (name.isNotEmpty) {
          final parts = name.split(' ');
          if (parts.length > 1) {
            initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
          } else {
            initials = parts[0][0].toUpperCase();
          }
        } else {
          initials = '?';
        }

        return Colleague(
          id: json['id'],
          name: name,
          initials: initials,
          backgroundColor: Colors.grey.shade800,
          textColor: Colors.white,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching colleagues: $e');
    }
  }

  void _handleLogsStream(List<Map<String, dynamic>> data) {
    try {
      _conciergeLogs = data.map((json) {
        // Map Supabase JSON to LogEntry
        LogEntryStatus status;
        switch(json['status']) {
          case 'completed': status = LogEntryStatus.completed; break;
          case 'pending': status = LogEntryStatus.pending; break;
          default: status = LogEntryStatus.active;
        }

        LogEntryType type;
        switch(json['type']) {
          case 'package': type = LogEntryType.package; break;
          case 'maintenance': type = LogEntryType.maintenance; break;
          case 'incident': type = LogEntryType.incident; break;
          case 'request': type = LogEntryType.request; break;
          default: type = LogEntryType.visitor;
        }

        final ts = DateTime.parse(json['timestamp']);

        return LogEntry(
          id: json['id'],
          type: type,
          title: json['title'],
          subtitle: json['subtitle'] ?? '',
          time: DateFormat('h:mm a').format(ts),
          date: DateFormat('yyyy-MM-dd').format(ts),
          status: status,
        );
      }).toList();
      _updateSosStateFromLogs();
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling logs stream: $e');
    }
  }

  void _updateSosStateFromLogs() {
    final hasActiveSos = _conciergeLogs.any((log) => 
      log.title == 'EMERGENCY SOS TRIGGERED' && 
      (log.status == LogEntryStatus.active || log.status == LogEntryStatus.pending)
    );

    if (hasActiveSos && _sosState != SosState.active) {
      _sosState = SosState.active;
    } else if (!hasActiveSos && _sosState == SosState.active) {
      _sosState = SosState.idle;
    }
  }

  void _handleSystemsStream(List<Map<String, dynamic>> data) {
    try {
      _buildingSystems = data.map((json) {
        BuildingSystemStatus status;
        switch(json['status']) {
          case 'error': status = BuildingSystemStatus.error; break;
          case 'warning': status = BuildingSystemStatus.warning; break;
          default: status = BuildingSystemStatus.operational;
        }

        BuildingSystemIconType iconType;
        switch(json['icon_type']) {
          case 'elevator': iconType = BuildingSystemIconType.elevator; break;
          case 'fire': iconType = BuildingSystemIconType.fire; break;
          case 'garage': iconType = BuildingSystemIconType.garage; break;
          default: iconType = BuildingSystemIconType.hvac;
        }

        return BuildingSystem(
          id: json['id'],
          name: json['name'],
          status: status,
          iconType: iconType,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling systems stream: $e');
    }
  }

  Future<void> _fetchShifts() async {
    try {
      final data = await _supabase.shifts.select();
      _upcomingShifts = data.map((json) {
        final start = DateTime.parse(json['start_time']);
        final end = DateTime.parse(json['end_time']);
        return Shift(
          id: json['id'],
          day: DateFormat('EEEE').format(start),
          date: DateFormat('MMM d').format(start),
          fullDate: DateFormat('yyyy-MM-dd').format(start),
          time: '${DateFormat('HH:mm').format(start)} - ${DateFormat('HH:mm').format(end)}',
          role: json['role'],
          location: json['location'],
          color: json['color_name'] ?? 'indigo',
          tasks: [], // Ignoring tasks decoding for brevity
          notes: json['notes'] ?? '',
        );
      }).toList();
      
      // Update calendar markers
      for (var i = 0; i < _weekCalendar.length; i++) {
        final date = _weekCalendar[i].fullDate;
        _weekCalendar[i] = _weekCalendar[i].copyWith(
          hasShift: _upcomingShifts.any((s) => s.fullDate == date)
        );
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching shifts: $e');
    }
  }

  Future<void> _fetchSwapRequests() async {
    if (_currentUserId == null) return;
    try {
      final data = await _supabase.swapRequests
          .select('''
            *,
            shift:shifts(*),
            requester:profiles!requestor_id(*),
            target:profiles!target_id(*)
          ''')
          .or('requestor_id.eq.$_currentUserId,target_id.eq.$_currentUserId')
          .order('timestamp', ascending: false);

      _swapRequests = data.map((json) {
        final isOutgoing = json['requestor_id'] == _currentUserId;
        final type = isOutgoing ? SwapRequestType.outgoing : SwapRequestType.incoming;
        
        final colleagueJson = isOutgoing ? json['target'] : json['requester'];
        
        String colleagueName = colleagueJson != null ? colleagueJson['name'] : 'Anyone';
        String colleagueId = colleagueJson != null ? colleagueJson['id'] : 'open';
        
        String initials = '';
        if (colleagueName.isNotEmpty && colleagueName != 'Anyone') {
          final parts = colleagueName.split(' ');
          if (parts.length > 1) {
            initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
          } else {
            initials = parts[0][0].toUpperCase();
          }
        } else {
          initials = '?';
        }

        final colleague = Colleague(
          id: colleagueId,
          name: colleagueName,
          initials: initials,
          backgroundColor: Colors.grey.shade800,
          textColor: Colors.white,
        );

        final shiftJson = json['shift'];
        final start = DateTime.parse(shiftJson['start_time']).toLocal();
        final end = DateTime.parse(shiftJson['end_time']).toLocal();
        
        final shift = Shift(
          id: shiftJson['id'],
          day: DateFormat('EEEE').format(start),
          date: DateFormat('MMM d').format(start),
          fullDate: DateFormat('yyyy-MM-dd').format(start),
          time: '${DateFormat('HH:mm').format(start)} - ${DateFormat('HH:mm').format(end)}',
          role: shiftJson['role'],
          location: shiftJson['location'],
          color: shiftJson['color_name'] ?? 'indigo',
          tasks: [],
          notes: shiftJson['notes'] ?? '',
        );

        SwapRequestStatus status;
        switch (json['status']) {
          case 'approved': status = SwapRequestStatus.approved; break;
          case 'declined': status = SwapRequestStatus.declined; break;
          default: status = SwapRequestStatus.pending;
        }

        return SwapRequest(
          id: json['id'],
          type: type,
          colleague: colleague,
          shift: shift,
          status: status,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching swap requests: $e');
    }
  }

  // Helper Methods
  String _getLocalDateStr(int offsetDays) {
    final d = DateTime.now().add(Duration(days: offsetDays));
    return DateFormat('yyyy-MM-dd').format(d);
  }

  String _getShortDateStr(int offsetDays) {
    final d = DateTime.now().add(Duration(days: offsetDays));
    return DateFormat('MMM d').format(d);
  }

  String _getDayName(int offsetDays) {
    final d = DateTime.now().add(Duration(days: offsetDays));
    return DateFormat('EEEE').format(d);
  }

  String formatDisplayDate(String dateStr) {
    if (dateStr.isEmpty) return 'Select Date';
    try {
      final d = DateFormat('yyyy-MM-dd').parse(dateStr);
      return DateFormat('MMM d, yyyy').format(d);
    } catch (_) {
      return dateStr;
    }
  }

  String formatDisplayTime(String timeStr) {
    if (timeStr.isEmpty) return 'Select Time';
    try {
      final parts = timeStr.split(':');
      if (parts.length < 2) return timeStr;
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final ampm = hour >= 12 ? 'PM' : 'AM';
      final h12 = hour % 12 == 0 ? 12 : hour % 12;
      return '$h12:$minute $ampm';
    } catch (_) {
      return timeStr;
    }
  }

  String formatLogDate(String isoDate) {
    final today = _getLocalDateStr(0);
    final yesterday = _getLocalDateStr(-1);
    
    if (isoDate == today) return 'Today';
    if (isoDate == yesterday) return 'Yesterday';
    
    try {
      final d = DateFormat('yyyy-MM-dd').parse(isoDate);
      return DateFormat('MMM d').format(d);
    } catch (_) {
      return isoDate;
    }
  }

  // Actions
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleSetting(String setting) {
    switch (setting) {
      case 'push':
        _pushNotifications = !_pushNotifications;
        break;
      case 'critical':
        _criticalAlerts = !_criticalAlerts;
        break;
      case 'haptic':
        _hapticFeedback = !_hapticFeedback;
        break;
    }
    notifyListeners();
  }

  void openSettings() {
    _isSettingsOpen = true;
    notifyListeners();
  }

  void closeSettings() {
    _isSettingsOpen = false;
    notifyListeners();
  }

  void setView(ViewType view) {
    _currentView = view;
    notifyListeners();
  }

  Future<void> resolveSystemIssue(String sysId) async {
    final index = _buildingSystems.indexWhere((s) => s.id == sysId);
    if (index == -1 || _buildingSystems[index].status == BuildingSystemStatus.operational) return;
    
    final sys = _buildingSystems[index];
    
    try {
      await _supabase.buildingSystems
          .update({'status': BuildingSystemStatus.operational.name})
          .eq('id', sysId);
          
      submitNewLog(
        '${sys.name} Reset',
        'System cleared and reset manually',
        LogEntryType.maintenance,
        overrideStatus: LogEntryStatus.completed,
      );
    } catch (e) {
      debugPrint('Error resolving system issue: $e');
    }
  }

  // SOS Actions
  void triggerSos() {
    _sosState = SosState.confirming;
    notifyListeners();
  }

  void cancelSosConfirmation() {
    _sosState = SosState.idle;
    notifyListeners();
  }

  void activateSos() {
    submitNewLog(
      'EMERGENCY SOS TRIGGERED',
      'System-wide alert broadcasted to available units.',
      LogEntryType.incident,
      overrideStatus: LogEntryStatus.active,
    );
  }

  Future<void> resolveSos() async {
    try {
      await _supabase.conciergeLogs
          .update({'status': LogEntryStatus.completed.displayName})
          .eq('title', 'EMERGENCY SOS TRIGGERED')
          .neq('status', LogEntryStatus.completed.displayName);
    } catch (e) {
      debugPrint('Error resolving SOS: $e');
    }
  }

  // Log Actions
  void openAddLog([LogEntryType type = LogEntryType.visitor]) {
    _defaultLogType = type;
    _isAddLogOpen = true;
    if (_currentView != ViewType.concierge) {
      _currentView = ViewType.concierge;
    }
    notifyListeners();
  }

  void closeAddLog() {
    _isAddLogOpen = false;
    notifyListeners();
  }

  Future<void> submitNewLog(
    String title,
    String subtitle,
    LogEntryType type, {
    DateTime? customDateTime,
    LogEntryStatus? overrideStatus,
  }) async {
    if (title.trim().isEmpty) return;
    if (_currentUserId == null) return;

    final createdAt = customDateTime ?? DateTime.now();

    LogEntryStatus calculatedStatus;
    if (type == LogEntryType.visitor || type == LogEntryType.maintenance) {
      calculatedStatus = LogEntryStatus.active;
    } else {
      calculatedStatus = LogEntryStatus.pending;
    }
    if (overrideStatus != null) calculatedStatus = overrideStatus;

    final entryData = {
      'user_id': _currentUserId,
      'title': title.trim(),
      'subtitle': subtitle.trim().isEmpty ? 'No additional details provided' : subtitle.trim(),
      'type': type.displayName,
      'status': calculatedStatus.displayName,
      'created_at': createdAt.toIso8601String(),
    };

    try {
      await _supabase.conciergeLogs.insert(entryData);
      closeAddLog();
      // optimistic update is handled by the realtime listener ideally, 
      // but if we want it instant we can add it here.
      // Wait, let's just let realtime listener handle it.
    } catch (e) {
      debugPrint('Error inserting log: $e');
    }
  }

  void toggleClockIn() {
    if (_isClockedIn) {
      _isClockedIn = false;
      _clockInTime = null;
    } else {
      _isClockedIn = true;
      _clockInTime = DateTime.now();
    }
    notifyListeners();
  }

  void selectScheduleDate(String dateStr) {
    _selectedScheduleDate = dateStr;
    notifyListeners();
  }

  void openShiftDetails(Shift shift) {
    _selectedShiftId = shift.id;
    notifyListeners();
  }

  void closeShiftDetails() {
    _selectedShiftId = null;
    notifyListeners();
  }

  Future<void> updateShiftColor(String shiftId, String color) async {
    try {
      await _supabase.shifts
          .update({'color_tag': color})
          .eq('id', shiftId);
    } catch (e) {
      debugPrint('Error updating shift color: $e');
    }
  }

  Future<void> markLogCompleted(String id) async {
    try {
      await _supabase.conciergeLogs
          .update({'status': LogEntryStatus.completed.displayName})
          .eq('id', id);
    } catch (e) {
      debugPrint('Error marking log completed: $e');
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void updateLogSearchQuery(String query) {
    _logSearchQuery = query;
    notifyListeners();
  }

  void updateLogDateFilter(String filter) {
    _logDateFilter = filter;
    notifyListeners();
  }

  void updateLogStatusFilter(String filter) {
    _logStatusFilter = filter;
    notifyListeners();
  }

  void updateLogTypeFilter(String filter) {
    _logTypeFilter = filter;
    notifyListeners();
  }

  void updateCustomDateStart(DateTime? date) {
    _customDateStart = date;
    notifyListeners();
  }

  void updateCustomDateEnd(DateTime? date) {
    _customDateEnd = date;
    notifyListeners();
  }

  void toggleProtocolFavorite(String id) {
    final index = _safetyProtocols.indexWhere((p) => p.id == id);
    if (index != -1) {
      _safetyProtocols[index] = _safetyProtocols[index].copyWith(
        isFavorite: !_safetyProtocols[index].isFavorite,
      );
      notifyListeners();
    }
  }

  void addTask(String shiftId, String taskDesc) {
    if (taskDesc.trim().isEmpty) return;
    final index = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      final tasks = List<ShiftTask>.from(_upcomingShifts[index].tasks ?? []);
      tasks.add(ShiftTask(
        id: 't_${_now.millisecondsSinceEpoch}',
        desc: taskDesc.trim(),
      ));
      _upcomingShifts[index] = _upcomingShifts[index].copyWith(tasks: tasks);
      notifyListeners();
    }
  }

  void removeTask(String shiftId, String taskId) {
    final index = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      final tasks = (_upcomingShifts[index].tasks ?? []).where((t) => t.id != taskId).toList();
      _upcomingShifts[index] = _upcomingShifts[index].copyWith(tasks: tasks);
      notifyListeners();
    }
  }

  void toggleTaskCompletion(String shiftId, String taskId) {
    final shiftIndex = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (shiftIndex != -1) {
      final tasks = List<ShiftTask>.from(_upcomingShifts[shiftIndex].tasks ?? []);
      final taskIndex = tasks.indexWhere((t) => t.id == taskId);
      if (taskIndex != -1) {
        tasks[taskIndex] = tasks[taskIndex].copyWith(completed: !tasks[taskIndex].completed);
        _upcomingShifts[shiftIndex] = _upcomingShifts[shiftIndex].copyWith(tasks: tasks);
        notifyListeners();
      }
    }
  }

  void updateNotes(String shiftId, String notes) {
    final index = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      _upcomingShifts[index] = _upcomingShifts[index].copyWith(notes: notes);
      notifyListeners();
    }
  }

  void setShiftsTab(ShiftsTab tab) {
    _shiftsTab = tab;
    notifyListeners();
  }

  void openSwapModal(String shiftId) {
    _activeSwapModalShiftId = shiftId;
    _selectedColleagueIdForSwap = null;
    notifyListeners();
  }

  void closeSwapModal() {
    _activeSwapModalShiftId = null;
    _selectedColleagueIdForSwap = null;
    notifyListeners();
  }

  void selectColleagueForSwap(String id) {
    _selectedColleagueIdForSwap = id;
    notifyListeners();
  }

  Future<void> submitSwapRequest() async {
    if (_activeSwapModalShiftId == null || _selectedColleagueIdForSwap == null || _currentUserId == null) return;

    try {
      await _supabase.swapRequests.insert({
        'shift_id': _activeSwapModalShiftId,
        'requestor_id': _currentUserId,
        'target_id': _selectedColleagueIdForSwap == 'open' ? null : _selectedColleagueIdForSwap,
        'status': SwapRequestStatus.pending.displayName.toLowerCase(),
      });

      closeSwapModal();
      closeShiftDetails();
      setShiftsTab(ShiftsTab.board);
    } catch (e) {
      debugPrint('Error submit swap request: $e');
    }
  }

  Future<void> respondToSwap(String requestId, SwapRequestStatus response) async {
    try {
      if (response == SwapRequestStatus.approved) {
        final swapReq = await _supabase.swapRequests.select('shift_id').eq('id', requestId).single();
        final shiftId = swapReq['shift_id'] as String;

        if (_currentUserId != null) {
          await _supabase.shifts.update({'colleague_id': _currentUserId}).eq('id', shiftId);
        }
      }

      await _supabase.swapRequests
          .update({'status': response.displayName.toLowerCase()})
          .eq('id', requestId);
          
    } catch (e) {
      debugPrint('Error respond to swap: $e');
    }
  }

  Future<void> cancelSwapRequest(String requestId) async {
    try {
      await _supabase.swapRequests.delete().eq('id', requestId);
    } catch (e) {
      debugPrint('Error cancel swap: $e');
    }
  }

  void setSafetyTab(SafetyTab tab) {
    _safetyTab = tab;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
