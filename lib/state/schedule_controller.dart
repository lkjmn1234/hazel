import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/l10n_helpers.dart';
import '../models/booking.dart';
import '../models/routine.dart';
import '../models/schedule_calendar.dart';
import '../models/schedule_item.dart';
import '../services/local_storage_service.dart';
import '../services/schedule_engine.dart';
import '../theme/hazel_theme.dart';

/// Central offline-first state manager for Hazel's personal events, tasks,
/// bookings, availability rules, and recurring time blocks.
class ScheduleController extends ChangeNotifier {
  ScheduleController(
    this._storage, {
    DateTime? initialDate,
  }) : _selectedDate = ScheduleEngine.dateOnly(initialDate ?? DateTime.now()) {
    _hydrate();
  }

  final LocalStorageService _storage;

  DateTime _selectedDate;
  List<ScheduleItem> _items = <ScheduleItem>[];
  List<Booking> _bookings = <Booking>[];
  List<RoutineBlock> _routines = <RoutineBlock>[];
  List<ScheduleCalendar> _calendars = <ScheduleCalendar>[];
  AvailabilitySettings _availability = const AvailabilitySettings();
  HazelThemeMode _themeMode = HazelThemeMode.system;
  HazelLocaleMode _localeMode = HazelLocaleMode.system;
  ReminderLead _defaultReminder = ReminderLead.fifteenMin;
  ScheduleBackup? _lastClearBackup;

  final Map<String, List<TimelineEntry>> _entriesCache =
      <String, List<TimelineEntry>>{};
  final Map<String, DaySummary> _summaryCache = <String, DaySummary>{};
  final Map<String, List<TimeSlot>> _slotsCache = <String, List<TimeSlot>>{};
  Map<String, ScheduleCalendar> _calendarMap = <String, ScheduleCalendar>{};
  Set<String> _visibleCalendarIdsCache = <String>{};

  void _invalidateCaches() {
    _entriesCache.clear();
    _summaryCache.clear();
    _slotsCache.clear();
    _calendarMap = {for (final c in _calendars) c.id: c};
    _visibleCalendarIdsCache = _calendars
        .where((c) => c.isVisible)
        .map((c) => c.id)
        .toSet();
  }

  void _notifyDataChanged() {
    _invalidateCaches();
    notifyListeners();
  }

  DateTime get selectedDate => _selectedDate;
  List<ScheduleItem> get items => List.unmodifiable(_items);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<RoutineBlock> get routines => List.unmodifiable(_routines);
  List<ScheduleCalendar> get calendars => List.unmodifiable(_calendars);
  Set<String> get visibleCalendarIds => _visibleCalendarIdsCache;
  bool get allCalendarsVisible =>
      _calendars.isNotEmpty &&
      _visibleCalendarIdsCache.length == _calendars.length;
  int get visibleCalendarsCount => _visibleCalendarIdsCache.length;
  String get defaultCalendarId {
    final visible = _calendars.where((c) => c.isVisible);
    if (visible.isNotEmpty) return visible.first.id;
    if (_calendars.isNotEmpty) return _calendars.first.id;
    return ScheduleCalendar.defaultPersonalId;
  }

  ScheduleCalendar calendarById(String id) {
    final found = _calendarMap[id];
    if (found != null) return found;
    return _calendars.isNotEmpty
        ? _calendars.first
        : ScheduleCalendar.defaults().first;
  }

  int entryCountForCalendar(String calendarId) {
    final itemsCount = _items.where((e) => e.calendarId == calendarId).length;
    final bookingsCount = _bookings
        .where((b) => b.calendarId == calendarId)
        .length;
    final routinesCount = _routines
        .where((r) => r.calendarId == calendarId)
        .length;
    return itemsCount + bookingsCount + routinesCount;
  }

  AvailabilitySettings get availability => _availability;
  HazelThemeMode get themeMode => _themeMode;
  HazelLocaleMode get localeMode => _localeMode;
  ReminderLead get defaultReminder => _defaultReminder;
  ScheduleBackup? get lastClearBackup => _lastClearBackup;
  bool get canRestoreCleared => _lastClearBackup != null;

  void _hydrate() {
    final existing = _storage.load();
    final snapshot = existing ?? LocalStorageService.createSampleSnapshot();
    _items = List<ScheduleItem>.from(snapshot.items);
    _bookings = List<Booking>.from(snapshot.bookings);
    _routines = List<RoutineBlock>.from(snapshot.routines);
    _calendars = snapshot.calendars.isNotEmpty
        ? List<ScheduleCalendar>.from(snapshot.calendars)
        : ScheduleCalendar.defaults(
            traditionalChinese: snapshot.localeMode == HazelLocaleMode.zhHant,
          );
    _availability = snapshot.availability;
    _themeMode = snapshot.themeMode;
    _localeMode = snapshot.localeMode;
    _defaultReminder = snapshot.defaultReminder;
    _lastClearBackup = snapshot.lastClearBackup;
    _invalidateCaches();
    if (existing == null) {
      unawaited(_persist());
    }
  }

  Future<void> _persist() async {
    await _storage.save(
      HazelSnapshot(
        items: _items,
        bookings: _bookings,
        routines: _routines,
        calendars: _calendars,
        availability: _availability,
        themeMode: _themeMode,
        defaultReminder: _defaultReminder,
        localeMode: _localeMode,
        lastClearBackup: _lastClearBackup,
      ),
    );
  }

  String _nextId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  void selectDate(DateTime day) {
    final normalized = ScheduleEngine.dateOnly(day);
    if (ScheduleEngine.isSameDay(normalized, _selectedDate)) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  void jumpToToday() => selectDate(DateTime.now());

  List<TimelineEntry> entriesForDate(
    DateTime day, {
    bool includeCancelledBookings = false,
    bool respectCalendarVisibility = true,
  }) {
    final cacheKey =
        '${ScheduleEngine.dateKey(day)}|${includeCancelledBookings ? 1 : 0}|${respectCalendarVisibility ? 1 : 0}';
    return _entriesCache.putIfAbsent(
      cacheKey,
      () => ScheduleEngine.entriesForDate(
        day: day,
        items: _items,
        bookings: _bookings,
        routines: _routines,
        includeCancelledBookings: includeCancelledBookings,
        visibleCalendarIds: respectCalendarVisibility
            ? _visibleCalendarIdsCache
            : null,
      ),
    );
  }

  DaySummary summarizeDay(
    DateTime day, {
    bool respectCalendarVisibility = true,
  }) {
    final cacheKey =
        '${ScheduleEngine.dateKey(day)}|${respectCalendarVisibility ? 1 : 0}';
    return _summaryCache.putIfAbsent(cacheKey, () {
      final entries = entriesForDate(
        day,
        respectCalendarVisibility: respectCalendarVisibility,
      );
      var memosCount = 0;
      var tasksTotal = 0;
      var tasksCompleted = 0;
      var activeBookingsCount = 0;
      var eventsCount = 0;
      for (final entry in entries) {
        switch (entry.source) {
          case TimelineEntrySource.memo:
            memosCount++;
          case TimelineEntrySource.routine:
            break;
          case TimelineEntrySource.task:
            tasksTotal++;
            if (entry.isCompleted) tasksCompleted++;
          case TimelineEntrySource.booking:
            if (entry.booking?.status != BookingStatus.cancelled) {
              activeBookingsCount++;
            }
          case TimelineEntrySource.event:
            eventsCount++;
        }
      }
      return DaySummary(
        memosCount: memosCount,
        tasksTotal: tasksTotal,
        tasksCompleted: tasksCompleted,
        activeBookingsCount: activeBookingsCount,
        eventsCount: eventsCount,
      );
    });
  }

  List<TimelineEntry> findConflicts({
    required DateTime start,
    required DateTime end,
    String? excludeSourceId,
  }) {
    final dayEntries = entriesForDate(
      start,
      respectCalendarVisibility: false,
    );
    return dayEntries.where((entry) {
      if (entry.isAllDay) return false;
      if (entry.source == TimelineEntrySource.task) return false;
      if (excludeSourceId != null && entry.sourceId == excludeSourceId) {
        return false;
      }
      return start.isBefore(entry.endTime) && entry.startTime.isBefore(end);
    }).toList();
  }

  List<TimeSlot> computeAvailableSlots({
    required DateTime day,
    required int durationMinutes,
    DateTime? nowOverride,
  }) {
    if (nowOverride != null) {
      return ScheduleEngine.computeAvailableSlots(
        day: day,
        durationMinutes: durationMinutes,
        availability: _availability,
        items: _items,
        bookings: _bookings,
        routines: _routines,
        nowOverride: nowOverride,
      );
    }
    final now = DateTime.now();
    final dayKey = ScheduleEngine.dateKey(day);
    final isToday = ScheduleEngine.isSameDay(day, now);
    final timeBucket = isToday ? '${now.hour}:${now.minute}' : 'any';
    final cacheKey = '$dayKey|$durationMinutes|$timeBucket';
    return _slotsCache.putIfAbsent(
      cacheKey,
      () => ScheduleEngine.computeAvailableSlots(
        day: day,
        durationMinutes: durationMinutes,
        availability: _availability,
        items: _items,
        bookings: _bookings,
        routines: _routines,
        nowOverride: now,
      ),
    );
  }

  int routineStreak(RoutineBlock routine, {DateTime? referenceDay}) {
    return ScheduleEngine.computeRoutineStreak(
      routine,
      referenceDay: referenceDay,
    );
  }

  // ---------------------------------------------------------------------------
  // Multi-Calendar Management & Visibility Filtering
  // ---------------------------------------------------------------------------

  Future<void> toggleCalendarVisibility(String calendarId) async {
    final index = _calendars.indexWhere((c) => c.id == calendarId);
    if (index < 0) return;
    _calendars[index] = _calendars[index].copyWith(
      isVisible: !_calendars[index].isVisible,
    );
    _notifyDataChanged();
    await _persist();
  }

  Future<void> showOnlyCalendar(String calendarId) async {
    _calendars = _calendars
        .map((c) => c.copyWith(isVisible: c.id == calendarId))
        .toList();
    _notifyDataChanged();
    await _persist();
  }

  Future<void> showAllCalendars() async {
    _calendars = _calendars.map((c) => c.copyWith(isVisible: true)).toList();
    _notifyDataChanged();
    await _persist();
  }

  Future<ScheduleCalendar> saveCalendar(ScheduleCalendar calendar) async {
    final normalized = calendar.id.isEmpty
        ? calendar.copyWith(id: _nextId('cal'))
        : calendar;
    final index = _calendars.indexWhere((c) => c.id == normalized.id);
    if (index >= 0) {
      _calendars[index] = normalized;
    } else {
      _calendars.add(normalized);
    }
    _notifyDataChanged();
    await _persist();
    return normalized;
  }

  Future<bool> deleteCalendar(String calendarId) async {
    if (_calendars.length <= 1) return false;
    final exists = _calendars.any((c) => c.id == calendarId);
    if (!exists) return false;
    _calendars.removeWhere((c) => c.id == calendarId);
    final fallbackId = _calendars.first.id;

    _items = _items
        .map(
          (e) => e.calendarId == calendarId
              ? e.copyWith(calendarId: fallbackId)
              : e,
        )
        .toList();
    _bookings = _bookings
        .map(
          (b) => b.calendarId == calendarId
              ? b.copyWith(calendarId: fallbackId)
              : b,
        )
        .toList();
    _routines = _routines
        .map(
          (r) => r.calendarId == calendarId
              ? r.copyWith(calendarId: fallbackId)
              : r,
        )
        .toList();

    _notifyDataChanged();
    await _persist();
    return true;
  }

  // ---------------------------------------------------------------------------
  // Personal Events, Time Blocks, and Tasks
  // ---------------------------------------------------------------------------

  Future<ScheduleItem> saveItem(ScheduleItem item) async {
    final normalized = item.id.isEmpty
        ? item.copyWith(id: _nextId('itm'))
        : item;
    final index = _items.indexWhere((e) => e.id == normalized.id);
    if (index >= 0) {
      _items[index] = normalized;
    } else {
      _items.add(normalized);
    }
    _notifyDataChanged();
    await _persist();
    return normalized;
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((e) => e.id == id);
    _notifyDataChanged();
    await _persist();
  }

  Future<void> toggleItemCompletion(String id, String dateKey) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index < 0) return;
    final item = _items[index];
    final updatedKeys = List<String>.from(item.completedDateKeys);
    if (updatedKeys.contains(dateKey)) {
      updatedKeys.remove(dateKey);
    } else {
      updatedKeys.add(dateKey);
    }
    _items[index] = item.copyWith(completedDateKeys: updatedKeys);
    _notifyDataChanged();
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // General Bookings & Availability
  // ---------------------------------------------------------------------------

  Future<Booking> createBooking({
    required String title,
    required DateTime startTime,
    required int durationMinutes,
    String withWhom = '',
    String contact = '',
    String notes = '',
    BookingStatus status = BookingStatus.confirmed,
    HazelColorTag colorTag = HazelColorTag.pink,
    String? calendarId,
  }) async {
    final booking = Booking(
      id: _nextId('bk'),
      title: title.trim(),
      withWhom: withWhom.trim(),
      contact: contact.trim(),
      startTime: startTime,
      endTime: startTime.add(Duration(minutes: durationMinutes.clamp(15, 720))),
      notes: notes.trim(),
      status: status,
      colorTag: colorTag,
      calendarId: calendarId ?? defaultCalendarId,
    );
    _bookings.add(booking);
    _notifyDataChanged();
    await _persist();
    return booking;
  }

  Future<void> saveBooking(Booking booking) async {
    final normalized = booking.id.isEmpty
        ? booking.copyWith(id: _nextId('bk'))
        : booking;
    final index = _bookings.indexWhere((b) => b.id == normalized.id);
    if (index >= 0) {
      _bookings[index] = normalized;
    } else {
      _bookings.add(normalized);
    }
    _notifyDataChanged();
    await _persist();
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index < 0) return;
    _bookings[index] = _bookings[index].copyWith(status: status);
    _notifyDataChanged();
    await _persist();
  }

  Future<void> deleteBooking(String bookingId) async {
    _bookings.removeWhere((b) => b.id == bookingId);
    _notifyDataChanged();
    await _persist();
  }

  Future<void> updateAvailability(AvailabilitySettings settings) async {
    _availability = settings;
    _notifyDataChanged();
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Recurring Routines & Protected Time Blocks
  // ---------------------------------------------------------------------------

  Future<void> saveRoutine(RoutineBlock routine) async {
    final normalized = routine.id.isEmpty
        ? routine.copyWith(id: _nextId('rtn'))
        : routine;
    final index = _routines.indexWhere((r) => r.id == normalized.id);
    if (index >= 0) {
      _routines[index] = normalized;
    } else {
      _routines.add(normalized);
    }
    _notifyDataChanged();
    await _persist();
  }

  Future<void> deleteRoutine(String routineId) async {
    _routines.removeWhere((r) => r.id == routineId);
    _notifyDataChanged();
    await _persist();
  }

  Future<void> toggleRoutineEnabled(String routineId, bool enabled) async {
    final index = _routines.indexWhere((r) => r.id == routineId);
    if (index < 0) return;
    _routines[index] = _routines[index].copyWith(isEnabled: enabled);
    _notifyDataChanged();
    await _persist();
  }

  Future<void> toggleRoutineCompletion(String routineId, String dateKey) async {
    final index = _routines.indexWhere((r) => r.id == routineId);
    if (index < 0) return;
    final routine = _routines[index];
    final updated = List<String>.from(routine.completedDateKeys);
    if (updated.contains(dateKey)) {
      updated.remove(dateKey);
    } else {
      updated.add(dateKey);
    }
    _routines[index] = routine.copyWith(completedDateKeys: updated);
    _notifyDataChanged();
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Preferences & Sample Data Utilities
  // ---------------------------------------------------------------------------

  Future<void> setThemeMode(HazelThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> setLocaleMode(HazelLocaleMode mode) async {
    if (_localeMode == mode) return;
    _localeMode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> setDefaultReminder(ReminderLead lead) async {
    if (_defaultReminder == lead) return;
    _defaultReminder = lead;
    notifyListeners();
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // One-Tap Clear Day / Clear Week & Undo Restore
  // ---------------------------------------------------------------------------

  void _captureBackup(ClearBackupScope scope, DateTime targetDate) {
    _lastClearBackup = ScheduleBackup(
      scope: scope,
      targetDate: ScheduleEngine.dateOnly(targetDate),
      items: List<ScheduleItem>.from(_items),
      bookings: List<Booking>.from(_bookings),
      routines: List<RoutineBlock>.from(_routines),
    );
  }

  /// Clears all events, memos, tasks, bookings, and routine occurrences on [day],
  /// preserving recurring items/routines on other days and saving an undo backup.
  Future<bool> clearDay(DateTime day) async {
    final target = ScheduleEngine.dateOnly(day);
    return _clearDates(
      dates: <DateTime>[target],
      scope: ClearBackupScope.day,
      anchor: target,
    );
  }

  /// Clears all occurrences across the Monday–Sunday week containing [day],
  /// preserving other weeks and saving an undo backup.
  Future<bool> clearWeek(DateTime day) async {
    final normalized = ScheduleEngine.dateOnly(day);
    final monday = normalized.subtract(
      Duration(days: normalized.weekday - DateTime.monday),
    );
    final weekDays = List<DateTime>.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    );
    return _clearDates(
      dates: weekDays,
      scope: ClearBackupScope.week,
      anchor: monday,
    );
  }

  Future<bool> _clearDates({
    required List<DateTime> dates,
    required ClearBackupScope scope,
    required DateTime anchor,
  }) async {
    final hasAny = dates.any(
      (d) => entriesForDate(
        d,
        includeCancelledBookings: true,
        respectCalendarVisibility: false,
      ).isNotEmpty,
    );
    if (!hasAny) return false;

    _captureBackup(scope, anchor);

    final targetKeys = dates.map(ScheduleEngine.dateKey).toSet();

    final updatedItems = <ScheduleItem>[];
    for (final item in _items) {
      if (item.recurrence == RecurrenceRule.none) {
        final itemKey = ScheduleEngine.dateKey(item.startTime);
        if (!targetKeys.contains(itemKey)) {
          updatedItems.add(item);
        }
      } else {
        final matchingKeys = dates
            .where((d) => ScheduleEngine.itemOccursOnDate(item, d))
            .map(ScheduleEngine.dateKey)
            .toList();
        if (matchingKeys.isEmpty) {
          updatedItems.add(item);
        } else {
          final mergedExcluded = <String>{
            ...item.excludedDateKeys,
            ...matchingKeys,
          }.toList();
          updatedItems.add(item.copyWith(excludedDateKeys: mergedExcluded));
        }
      }
    }
    _items = updatedItems;

    _bookings = _bookings
        .where((b) => !targetKeys.contains(ScheduleEngine.dateKey(b.startTime)))
        .toList();

    _routines = _routines.map((routine) {
      final matchingKeys = dates
          .where((d) => routine.occursOn(d))
          .map(ScheduleEngine.dateKey)
          .toList();
      if (matchingKeys.isEmpty) return routine;
      final mergedExcluded = <String>{
        ...routine.excludedDateKeys,
        ...matchingKeys,
      }.toList();
      return routine.copyWith(excludedDateKeys: mergedExcluded);
    }).toList();

    _notifyDataChanged();
    await _persist();
    return true;
  }

  /// Restores the schedule state captured before the last clear operation.
  Future<bool> restoreLastCleared() async {
    final backup = _lastClearBackup;
    if (backup == null) return false;
    _items = List<ScheduleItem>.from(backup.items);
    _bookings = List<Booking>.from(backup.bookings);
    _routines = List<RoutineBlock>.from(backup.routines);
    _lastClearBackup = null;
    _notifyDataChanged();
    await _persist();
    return true;
  }

  Future<void> dismissRestoreBackup() async {
    if (_lastClearBackup == null) return;
    _lastClearBackup = null;
    notifyListeners();
    await _persist();
  }

  Future<void> loadSampleData({bool traditionalChinese = false}) async {
    final sample = LocalStorageService.createSampleSnapshot(
      traditionalChinese: traditionalChinese,
    );
    _items = List<ScheduleItem>.from(sample.items);
    _bookings = List<Booking>.from(sample.bookings);
    _routines = List<RoutineBlock>.from(sample.routines);
    _calendars = List<ScheduleCalendar>.from(sample.calendars);
    _availability = sample.availability;
    _lastClearBackup = null;
    _notifyDataChanged();
    await _persist();
  }

  Future<void> clearAllScheduleData() async {
    _captureBackup(ClearBackupScope.all, _selectedDate);
    _items = <ScheduleItem>[];
    _bookings = <Booking>[];
    _routines = <RoutineBlock>[];
    _notifyDataChanged();
    await _persist();
  }
}
