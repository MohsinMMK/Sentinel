import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';
import 'clock_notifier.dart';

enum ViewType { dashboard, shifts, concierge, safety, reports }

enum SosState { idle, confirming, active }

enum SafetyTab { protocols, cameras }

enum ShiftsTab { schedule, board }

class AppController extends ChangeNotifier {

  AppController() {
    _init();
    _initConnectivity();
  }
  final _supabase = SupabaseService();
  String? _currentUserId;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  final List<RealtimeChannel> _channels = [];

  // Connectivity
  bool _isOnline = true;
  bool get isOnline => _isOnline;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  void _initConnectivity() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = results.isNotEmpty && !results.contains(ConnectivityResult.none);
      if (wasOnline != _isOnline) {
        notifyListeners();
        if (_isOnline && _currentUserId != null) {
          // Refresh key data when coming back online
          _fetchShifts();
          _fetchSwapRequests();
        }
      }
    });
  }

  /// Retry wrapper for async Supabase calls.
  static Future<T?> _withRetry<T>(Future<T> Function() fn, {int retries = 3}) async {
    for (var attempt = 0; attempt < retries; attempt++) {
      try {
        return await fn();
      } catch (e) {
        if (attempt == retries - 1) {
          debugPrint('Retry exhausted after $retries attempts: $e');
          return null;
        }
        await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
      }
    }
    return null;
  }

  // Live Clock — isolated in its own ValueNotifier so time updates don't
  // rebuild the entire app. Widgets use ValueListenableBuilder to listen
  // selectively per https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html
  final ClockNotifier _clock = ClockNotifier();
  ValueListenable<DateTime> get clockNotifier => _clock;

  // Theme & Settings State
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;
  final ValueNotifier<bool> isDarkModeNotifier = ValueNotifier<bool>(false);
  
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

  // Debounce timers
  Timer? _searchDebounceTimer;
  Timer? _logSearchDebounceTimer;

  // Add Log State
  bool _isAddLogOpen = false;
  bool get isAddLogOpen => _isAddLogOpen;
  
  LogEntryType _defaultLogType = LogEntryType.visitor;
  LogEntryType get defaultLogType => _defaultLogType;

  // Selected Shift
  String? _selectedShiftId;
  String? get selectedShiftId => _selectedShiftId;
  
  Shift? get selectedShift {
    if (_selectedShiftId == null || _upcomingShifts.isEmpty) return null;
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
  String _userName = 'Alex Carter';
  String get userName => _userName;

  UserRole _userRole = UserRole.guard;
  UserRole get userRole => _userRole;
  String get userRoleDisplay => _userRole.displayName;
  bool hasPermission(Permission p) => _userRole.hasPermission(p);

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

  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;

  // Create Shift State
  bool _isCreateShiftOpen = false;
  bool get isCreateShiftOpen => _isCreateShiftOpen;

  // Audit Log State
  bool _isAuditLogOpen = false;
  bool get isAuditLogOpen => _isAuditLogOpen;

  List<AuditEntry> _auditLog = [];
  List<AuditEntry> get auditLog => _auditLog;

  // Reports State
  List<DailyStats> _dailyStats = [];
  List<DailyStats> get dailyStats => _dailyStats;

  String _reportsPeriod = '7d';
  String get reportsPeriod => _reportsPeriod;

  bool _isNotificationPanelOpen = false;
  bool get isNotificationPanelOpen => _isNotificationPanelOpen;

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  // Computed Properties — delegated to ClockNotifier
  String get currentTimeString => _clock.currentTimeString;

  String get greeting => _clock.greeting;

  int get pendingIncomingSwapsCount => _swapRequests.where((r) => r.type == SwapRequestType.incoming && r.status == SwapRequestStatus.pending).length;

  int get outgoingSwapsCount => _swapRequests.where((r) => r.type == SwapRequestType.outgoing).length;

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
      case 'Last 24 Hours':
        logs = logs.where((l) => l.date == today || l.date == yesterday).toList();
      case 'Past 7 Days':
        logs = logs.where((l) => l.date.compareTo(sevenDaysAgo) >= 0 && l.date.compareTo(today) <= 0).toList();
      case 'Custom Range':
        if (_customDateStart != null) {
          final startStr = DateFormat('yyyy-MM-dd').format(_customDateStart!);
          logs = logs.where((l) => l.date.compareTo(startStr) >= 0).toList();
        }
        if (_customDateEnd != null) {
          final endStr = DateFormat('yyyy-MM-dd').format(_customDateEnd!);
          logs = logs.where((l) => l.date.compareTo(endStr) <= 0).toList();
        }
    }

    return logs;
  }

  List<Shift> get filteredUpcomingShifts => _upcomingShifts.where((s) => s.fullDate == _selectedScheduleDate).toList();

  int get pendingTasksCount => _conciergeLogs.where((l) => l.status == LogEntryStatus.pending).length;

  int get activeVisitorsCount => _conciergeLogs.where((l) => l.type == LogEntryType.visitor && l.status == LogEntryStatus.active).length;

  Shift? get nextShift {
    if (_upcomingShifts.isEmpty) return null;
    return _upcomingShifts.firstWhere(
      (s) => s.isToday,
      orElse: () => _upcomingShifts.first,
    );
  }

  String get clockInDuration => _clock.clockInDuration(_clockInTime);

  void _init() {
    // Clock is managed by ClockNotifier (no timer here).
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
      ));
    }
    _selectedScheduleDate = _getLocalDateStr(0);
  }

  Future<void> initializeForUser(String userId) async {
    if (_currentUserId == userId) return; // Prevent double initialization
    resetForLogout();
    _currentUserId = userId;
    
    // Fetch initial profile data
    try {
      final profileData = await _supabase.profiles.select().eq('id', userId).single();
      _userName = profileData['name'] as String;
      _userRole = UserRole.fromString(profileData['role'] as String?);
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }

    // Set up real-time stream listeners for logs and systems
    _subscriptions
      ..add(_supabase.conciergeLogs.stream(primaryKey: ['id']).order('timestamp').listen(_handleLogsStream))
      ..add(_supabase.buildingSystems.stream(primaryKey: ['id']).order('name').listen(_handleSystemsStream))
      ..add(_supabase.safetyProtocols.stream(primaryKey: ['id']).order('title').listen(_handleProtocolsStream))
      ..add(_supabase.cameraFeeds.stream(primaryKey: ['id']).order('name').listen(_handleCameraFeedsStream))
      ..add(_supabase.notifications.stream(primaryKey: ['id']).eq('user_id', userId)
          .order('created_at').listen(_handleNotificationsStream));

    _channels
      ..add(_supabase.subscribeToTable('profiles', (payload) {
        _fetchColleagues();
      }))
      ..add(_supabase.subscribeToTable('shifts', (payload) {
        _fetchShifts();
      }))
      ..add(_supabase.subscribeToTable('swap_requests', (payload) {
        _fetchSwapRequests();
      }));

    // Audit log stream for Lead+
    if (hasPermission(Permission.viewAuditLog)) {
      _channels.add(_supabase.subscribeToTable('audit_log', (payload) {
        _fetchAuditLog();
      }));
    }

    // Initial fetches for non-streamed data
    await Future.wait([
      _fetchColleagues(),
      _fetchShifts(),
      _fetchSwapRequests(),
      if (hasPermission(Permission.viewAuditLog)) _fetchAuditLog(),
      if (hasPermission(Permission.viewReports)) _fetchReports(),
    ]);
  }

  Future<void> _fetchColleagues() async {
    final data = await _withRetry(() => _supabase.profiles.select().order('name'));
    if (data == null) return;
    try {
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
          id: json['id'] as String,
          name: name,
          initials: initials,
          backgroundColor: Colors.grey.shade800,
          textColor: Colors.white,
          availabilityStatus: json['availability_status'] as String? ?? 'available',
          avatarUrl: json['avatar_url'] as String?,
          contactNumber: json['contact_number'] as String?,
          role: json['role'] as String? ?? 'Guard',
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error mapping colleagues: $e');
    }
  }

  void _handleLogsStream(List<Map<String, dynamic>> data) {
    try {
      _conciergeLogs = data.map((json) {
        // Map Supabase JSON to LogEntry
        final status = switch(json['status']) {
          'completed' => LogEntryStatus.completed,
          'pending' => LogEntryStatus.pending,
          _ => LogEntryStatus.active,
        };

        final type = switch(json['type']) {
          'package' => LogEntryType.package,
          'maintenance' => LogEntryType.maintenance,
          'incident' => LogEntryType.incident,
          'request' => LogEntryType.request,
          _ => LogEntryType.visitor,
        };

        final ts = DateTime.parse(json['timestamp'] as String);

        return LogEntry(
          id: json['id'] as String,
          type: type,
          title: json['title'] as String,
          subtitle: json['subtitle'] as String? ?? '',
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
        final status = switch(json['status']) {
          'error' => BuildingSystemStatus.error,
          'warning' => BuildingSystemStatus.warning,
          _ => BuildingSystemStatus.operational,
        };

        final iconType = switch(json['icon_type']) {
          'elevator' => BuildingSystemIconType.elevator,
          'fire' => BuildingSystemIconType.fire,
          'garage' => BuildingSystemIconType.garage,
          _ => BuildingSystemIconType.hvac,
        };

        return BuildingSystem(
          id: json['id'] as String,
          name: json['name'] as String,
          status: status,
          iconType: iconType,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling systems stream: $e');
    }
  }

  void _handleProtocolsStream(List<Map<String, dynamic>> data) {
    try {
      _safetyProtocols = data.map((json) => Protocol(
          id: json['id'] as String,
          title: json['title'] as String,
          category: json['category'] as String,
          description: json['description'] as String,
          isFavorite: json['is_favorite'] as bool? ?? false,
        )).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling protocols stream: $e');
    }
  }

  void _handleCameraFeedsStream(List<Map<String, dynamic>> data) {
    try {
      _cameraFeeds = data.map((json) {
        final status = switch (json['status']) {
          'live' => CameraStatus.live,
          'recording' => CameraStatus.recording,
          _ => CameraStatus.offline,
        };
        return CameraFeed(
          id: json['id'] as String,
          name: json['name'] as String,
          status: status,
          imgUrl: json['img_url'] as String? ?? '',
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling camera feeds stream: $e');
    }
  }

  void _handleNotificationsStream(List<Map<String, dynamic>> data) {
    try {
      _notifications = data.map((json) => AppNotification(
          id: json['id'] as String,
          type: json['type'] as String,
          title: json['title'] as String,
          body: json['body'] as String,
          isRead: json['is_read'] as bool? ?? false,
          createdAt: DateTime.parse(json['created_at'] as String),
          metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
        )).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling notifications stream: $e');
    }
  }

  Future<void> _fetchShifts() async {
    final data = await _withRetry(() => _supabase.shifts.select());
    if (data == null) return;
    try {
      _upcomingShifts = data.map((json) {
        final start = DateTime.parse(json['start_time'] as String);
        final end = DateTime.parse(json['end_time'] as String);
        return Shift(
          id: json['id'] as String,
          day: DateFormat('EEEE').format(start),
          date: DateFormat('MMM d').format(start),
          fullDate: DateFormat('yyyy-MM-dd').format(start),
          time: '${DateFormat('HH:mm').format(start)} - ${DateFormat('HH:mm').format(end)}',
          role: json['role'] as String,
          location: json['location'] as String,
          color: json['color_name'] as String? ?? 'indigo',
          tasks: (json['tasks'] as List<dynamic>?)?.map((t) => ShiftTask(
            id: t['id'] as String,
            desc: t['desc'] as String,
            completed: t['completed'] as bool? ?? false,
          )).toList() ?? [],
          notes: json['notes'] as String? ?? '',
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
      debugPrint('Error mapping shifts: $e');
    }
  }

  Future<void> _fetchSwapRequests() async {
    if (_currentUserId == null) return;
    final data = await _withRetry(() => _supabase.swapRequests
          .select('''
            *,
            shift:shifts(*),
            requester:profiles!requestor_id(*),
            target:profiles!target_id(*)
          ''')
          .or('requestor_id.eq.$_currentUserId,target_id.eq.$_currentUserId')
          .order('timestamp', ascending: false));

    if (data == null) return;
    try {
      _swapRequests = data.map((json) {
        final isOutgoing = json['requestor_id'] == _currentUserId;
        final type = isOutgoing ? SwapRequestType.outgoing : SwapRequestType.incoming;
        
        final colleagueJson = isOutgoing ? json['target'] : json['requester'];
        
        final String colleagueName = colleagueJson != null ? colleagueJson['name'] as String : 'Anyone';
        final String colleagueId = colleagueJson != null ? colleagueJson['id'] as String : 'open';
        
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

        final shiftJson = json['shift'] as Map<String, dynamic>?;
        if (shiftJson == null) return null;
        final start = DateTime.parse(shiftJson['start_time'] as String).toLocal();
        final end = DateTime.parse(shiftJson['end_time'] as String).toLocal();
        
        final shift = Shift(
          id: shiftJson['id'] as String,
          day: DateFormat('EEEE').format(start),
          date: DateFormat('MMM d').format(start),
          fullDate: DateFormat('yyyy-MM-dd').format(start),
          time: '${DateFormat('HH:mm').format(start)} - ${DateFormat('HH:mm').format(end)}',
          role: shiftJson['role'] as String,
          location: shiftJson['location'] as String,
          color: shiftJson['color_name'] as String? ?? 'indigo',
          tasks: [],
          notes: shiftJson['notes'] as String? ?? '',
        );

        final status = switch (json['status']) {
          'approved' => SwapRequestStatus.approved,
          'declined' => SwapRequestStatus.declined,
          _ => SwapRequestStatus.pending,
        };

        return SwapRequest(
          id: json['id'] as String,
          type: type,
          colleague: colleague,
          shift: shift,
          status: status,
        );
      }).whereType<SwapRequest>().toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error mapping swap requests: $e');
    }
  }

  Future<void> _fetchAuditLog() async {
    final data = await _withRetry(() => _supabase.auditLog
          .select('*, actor:profiles!actor_id(name)')
          .order('created_at', ascending: false)
          .limit(100));
    if (data == null) return;
    try {
      _auditLog = data.map((json) {
        final actorJson = json['actor'] as Map<String, dynamic>?;
        return AuditEntry(
          id: json['id'] as String,
          actorName: actorJson?['name'] as String? ?? 'System',
          action: json['action'] as String,
          targetType: json['target_type'] as String?,
          metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
          createdAt: DateTime.parse(json['created_at'] as String),
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error mapping audit log: $e');
    }
  }

  Future<void> _fetchReports() async {
    try {
      final days = switch (_reportsPeriod) {
        '7d' => 7,
        '30d' => 30,
        _ => 90,
      };
      final cutoff = DateTime.now().subtract(Duration(days: days));
      final cutoffStr = '${cutoff.year}-${cutoff.month.toString().padLeft(2, '0')}-${cutoff.day.toString().padLeft(2, '0')}';

      final data = await _withRetry(() => _supabase.client.from('daily_stats')
          .select()
          .gte('date', cutoffStr)
          .order('date'));
      if (data == null) return;
      _dailyStats = data.map((json) => DailyStats(
          date: json['date'].toString(),
          logCount: (json['log_count'] as num?)?.toInt() ?? 0,
          incidentCount: (json['incident_count'] as num?)?.toInt() ?? 0,
          sosCount: (json['sos_count'] as num?)?.toInt() ?? 0,
          shiftCount: (json['shift_count'] as num?)?.toInt() ?? 0,
          swapCount: (json['swap_count'] as num?)?.toInt() ?? 0,
          approvedSwaps: (json['approved_count'] as num?)?.toInt() ?? 0,
          declinedSwaps: (json['declined_count'] as num?)?.toInt() ?? 0,
        )).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error mapping reports: $e');
    }
  }

  Future<void> _syncTasksToSupabase(String shiftId, List<ShiftTask> tasks) async {
    try {
      final tasksJson = tasks.map((t) => {'id': t.id, 'desc': t.desc, 'completed': t.completed}).toList();
      await _supabase.shifts.update({'tasks': tasksJson}).eq('id', shiftId);
    } catch (e) {
      debugPrint('Error syncing tasks: $e');
    }
  }

  // Helper Methods
  String _getLocalDateStr(int offsetDays) {
    final d = DateTime.now().add(Duration(days: offsetDays));
    return DateFormat('yyyy-MM-dd').format(d);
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
    isDarkModeNotifier.value = _isDarkMode;
    notifyListeners();
  }

  void toggleSetting(String setting) {
    switch (setting) {
      case 'push':
        _pushNotifications = !_pushNotifications;
      case 'critical':
        _criticalAlerts = !_criticalAlerts;
      case 'haptic':
        _hapticFeedback = !_hapticFeedback;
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
    if (!hasPermission(Permission.resolveIssues)) return;
    final index = _buildingSystems.indexWhere((s) => s.id == sysId);
    if (index == -1 || _buildingSystems[index].status == BuildingSystemStatus.operational) return;
    
    final sys = _buildingSystems[index];
    
    try {
      await _supabase.buildingSystems
          .update({'status': BuildingSystemStatus.operational.name})
          .eq('id', sysId);
          
      await submitNewLog(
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
    if (!hasPermission(Permission.triggerSos)) return;
    submitNewLog(
      'EMERGENCY SOS TRIGGERED',
      'System-wide alert broadcasted to available units.',
      LogEntryType.incident,
      overrideStatus: LogEntryStatus.active,
    );
    _insertAuditEntry('sos_trigger');
  }

  Future<void> resolveSos() async {
    if (!hasPermission(Permission.triggerSos)) return;
    try {
      await _supabase.conciergeLogs
          .update({'status': LogEntryStatus.completed.displayName})
          .eq('title', 'EMERGENCY SOS TRIGGERED')
          .neq('status', LogEntryStatus.completed.displayName);
      await _insertAuditEntry('sos_resolve');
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
    if (!hasPermission(Permission.createLogs)) return;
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
      'timestamp': createdAt.toIso8601String(),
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
          .update({'color_name': color})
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
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void updateLogSearchQuery(String query) {
    _logSearchDebounceTimer?.cancel();
    _logSearchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      _logSearchQuery = query;
      notifyListeners();
    });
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

  Future<void> toggleProtocolFavorite(String id) async {
    final index = _safetyProtocols.indexWhere((p) => p.id == id);
    if (index != -1) {
      final newValue = !_safetyProtocols[index].isFavorite;
      _safetyProtocols[index] = _safetyProtocols[index].copyWith(
        isFavorite: newValue,
      );
      notifyListeners();
      await _supabase.safetyProtocols.update({'is_favorite': newValue}).eq('id', id);
    }
  }

  void addTask(String shiftId, String taskDesc) {
    if (!hasPermission(Permission.manageTasks)) return;
    if (taskDesc.trim().isEmpty) return;
    final index = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      final shift = _upcomingShifts[index];
      final tasks = List<ShiftTask>.from(shift.tasks ?? [])
        ..add(ShiftTask(
          id: 't_${DateTime.now().millisecondsSinceEpoch}',
          desc: taskDesc.trim(),
        ));
      _upcomingShifts[index] = shift.copyWith(tasks: tasks);
      notifyListeners();
      _syncTasksToSupabase(shiftId, tasks);
    }
  }

  void removeTask(String shiftId, String taskId) {
    if (!hasPermission(Permission.manageTasks)) return;
    final index = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      final tasks = (_upcomingShifts[index].tasks ?? []).where((t) => t.id != taskId).toList();
      _upcomingShifts[index] = _upcomingShifts[index].copyWith(tasks: tasks);
      notifyListeners();
      _syncTasksToSupabase(shiftId, tasks);
    }
  }

  void toggleTaskCompletion(String shiftId, String taskId) {
    if (!hasPermission(Permission.manageTasks)) return;
    final shiftIndex = _upcomingShifts.indexWhere((s) => s.id == shiftId);
    if (shiftIndex != -1) {
      final tasks = List<ShiftTask>.from(_upcomingShifts[shiftIndex].tasks ?? []);
      final taskIndex = tasks.indexWhere((t) => t.id == taskId);
      if (taskIndex != -1) {
        tasks[taskIndex] = tasks[taskIndex].copyWith(completed: !tasks[taskIndex].completed);
        _upcomingShifts[shiftIndex] = _upcomingShifts[shiftIndex].copyWith(tasks: tasks);
        notifyListeners();
        _syncTasksToSupabase(shiftId, tasks);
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
    if (!hasPermission(Permission.requestSwaps)) return;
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
    if (!hasPermission(Permission.approveSwaps)) return;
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

  void openNotificationPanel() {
    _isNotificationPanelOpen = true;
    notifyListeners();
  }

  void closeNotificationPanel() {
    _isNotificationPanelOpen = false;
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
      await _supabase.notifications.update({'is_read': true}).eq('id', id);
    }
  }

  Future<void> markAllNotificationsRead() async {
    final unreadIds = _notifications.where((n) => !n.isRead).map((n) => n.id).toList();
    if (unreadIds.isEmpty) return;
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
    for (final id in unreadIds) {
      await _supabase.notifications.update({'is_read': true}).eq('id', id);
    }
  }

  // Admin Panel State
  bool _isAdminPanelOpen = false;
  bool get isAdminPanelOpen => _isAdminPanelOpen;

  void openAdminPanel() {
    _isAdminPanelOpen = true;
    notifyListeners();
  }

  void closeAdminPanel() {
    _isAdminPanelOpen = false;
    notifyListeners();
  }

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    if (!hasPermission(Permission.manageUsers)) return;
    final colleagueIndex = _colleagues.indexWhere((c) => c.id == userId);
    if (colleagueIndex == -1) return;
    try {
      final colleague = _colleagues[colleagueIndex];
      final oldRole = colleague.role;

      await _supabase.profiles.update({'role': newRole.displayName}).eq('id', userId);
      await _insertAuditEntry('role_change', targetType: 'profile', targetId: userId,
        metadata: {'old_role': oldRole, 'new_role': newRole.displayName, 'user_name': colleague.name});
      await _fetchColleagues();
    } catch (e) {
      debugPrint('Error updating user role: $e');
    }
  }

  void openCreateShift() {
    _isCreateShiftOpen = true;
    notifyListeners();
  }

  void closeCreateShift() {
    _isCreateShiftOpen = false;
    notifyListeners();
  }

  void openAuditLog() {
    _isAuditLogOpen = true;
    notifyListeners();
  }

  void closeAuditLog() {
    _isAuditLogOpen = false;
    notifyListeners();
  }

  void setReportsPeriod(String period) {
    _reportsPeriod = period;
    _fetchReports();
  }

  Future<void> createShift({
    required String role,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    String colorName = 'indigo',
    String? colleagueId,
  }) async {
    if (!hasPermission(Permission.createShifts)) return;
    try {
      final data = <String, dynamic>{
        'role': role,
        'location': location,
        'start_time': startTime.toIso8601String(),
        'end_time': endTime.toIso8601String(),
        'color_name': colorName,
      };
      if (colleagueId != null) data['colleague_id'] = colleagueId;
      await _supabase.shifts.insert(data);
    } catch (e) {
      debugPrint('Error creating shift: $e');
    }
  }

  Future<void> deleteShift(String shiftId) async {
    if (!hasPermission(Permission.createShifts)) return;
    try {
      await _supabase.shifts.delete().eq('id', shiftId);
    } catch (e) {
      debugPrint('Error deleting shift: $e');
    }
  }

  Future<void> updateShift(String shiftId, {
    String? role,
    String? location,
    DateTime? startTime,
    DateTime? endTime,
    String? colorName,
    String? colleagueId,
  }) async {
    if (!hasPermission(Permission.createShifts)) return;
    try {
      final data = <String, dynamic>{};
      if (role != null) data['role'] = role;
      if (location != null) data['location'] = location;
      if (startTime != null) data['start_time'] = startTime.toIso8601String();
      if (endTime != null) data['end_time'] = endTime.toIso8601String();
      if (colorName != null) data['color_name'] = colorName;
      if (colleagueId != null) data['colleague_id'] = colleagueId;
      if (data.isNotEmpty) {
        await _supabase.shifts.update(data).eq('id', shiftId);
      }
    } catch (e) {
      debugPrint('Error updating shift: $e');
    }
  }

  void setSafetyTab(SafetyTab tab) {
    _safetyTab = tab;
    notifyListeners();
  }

  Future<void> _insertAuditEntry(String action, {String? targetType, String? targetId, Map<String, dynamic>? metadata}) async {
    if (_currentUserId == null) return;
    try {
      final data = <String, dynamic>{
        'actor_id': _currentUserId,
        'action': action,
      };
      if (targetType != null) data['target_type'] = targetType;
      if (targetId != null) data['target_id'] = targetId;
      if (metadata != null) data['metadata'] = metadata;
      await _supabase.auditLog.insert(data);
    } catch (e) {
      debugPrint('Error inserting audit entry: $e');
    }
  }

  void resetForLogout() {
    _currentUserId = null;
    _currentView = ViewType.dashboard;
    _isSettingsOpen = false;
    _isAddLogOpen = false;
    _isClockedIn = false;
    _clockInTime = null;
    _selectedShiftId = null;
    _activeSwapModalShiftId = null;
    _selectedColleagueIdForSwap = null;
    _isCreateShiftOpen = false;
    _isAuditLogOpen = false;
    _isNotificationPanelOpen = false;
    _sosState = SosState.idle;
    _searchDebounceTimer?.cancel();
    _logSearchDebounceTimer?.cancel();
    _searchQuery = '';
    _selectedCategory = 'All';
    _logSearchQuery = '';
    _logTypeFilter = 'All';
    _logStatusFilter = 'All';
    _logDateFilter = 'Today';
    _customDateStart = null;
    _customDateEnd = null;
    _reportsPeriod = '7d';
    _safetyTab = SafetyTab.protocols;
    _shiftsTab = ShiftsTab.schedule;

    _subscriptions
      ..forEach(_cancelSub)
      ..clear();
    _channels
      ..forEach(_removeChannel)
      ..clear();
    _connectivitySub?.cancel();
    _connectivitySub = null;

    _colleagues = [];
    _swapRequests = [];
    _upcomingShifts = [];
    _conciergeLogs = [];
    _safetyProtocols = [];
    _buildingSystems = [];
    _cameraFeeds = [];
    _notifications = [];
    _auditLog = [];
    _dailyStats = [];

    _init();
    notifyListeners();
  }

  @override
  void dispose() {
    _clock.dispose();
    _subscriptions
      ..forEach(_cancelSub)
      ..clear();
    _channels
      ..forEach(_removeChannel)
      ..clear();
    _connectivitySub?.cancel();
    super.dispose();
  }

  static void _cancelSub(StreamSubscription<dynamic> s) => s.cancel();
  static void _removeChannel(RealtimeChannel c) => Supabase.instance.client.removeChannel(c);
}
