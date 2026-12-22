import '../models/booking.dart';
import '../models/routine.dart';
import '../models/schedule_calendar.dart';
import '../models/schedule_item.dart';
import '../theme/hazel_theme.dart';

/// Source type of a unified [TimelineEntry] rendered on Today & Calendar views.
enum TimelineEntrySource {
  event('Event'),
  memo('Memo'),
  routine('Routine'),
  booking('Booking'),
  task('Task');

  const TimelineEntrySource(this.label);
  final String label;
}

/// Normalized timeline occurrence for a specific calendar day.
class TimelineEntry {
  const TimelineEntry({
    required this.sourceId,
    required this.source,
    required this.title,
    required this.subtitle,
    required this.startTime,
    required this.endTime,
    required this.colorTag,
    required this.dateKey,
    this.calendarId = ScheduleCalendar.defaultPersonalId,
    this.isAllDay = false,
    this.isCompleted = false,
    this.blocksBookings = true,
    this.statusBadge,
    this.scheduleItem,
    this.booking,
    this.routine,
  });

  final String sourceId;
  final TimelineEntrySource source;
  final String title;
  final String subtitle;
  final DateTime startTime;
  final DateTime endTime;
  final HazelColorTag colorTag;
  final String dateKey;
  final String calendarId;
  final bool isAllDay;
  final bool isCompleted;
  final bool blocksBookings;
  final String? statusBadge;
  final ScheduleItem? scheduleItem;
  final Booking? booking;
  final RoutineBlock? routine;

  int get durationMinutes => endTime.difference(startTime).inMinutes;

  bool get canToggleComplete =>
      source == TimelineEntrySource.task ||
      source == TimelineEntrySource.routine;
}

/// Summary statistics for a given day's schedule.
class DaySummary {
  const DaySummary({
    required this.memosCount,
    required this.tasksTotal,
    required this.tasksCompleted,
    required this.activeBookingsCount,
    required this.eventsCount,
  });

  final int memosCount;
  final int tasksTotal;
  final int tasksCompleted;
  final int activeBookingsCount;
  final int eventsCount;
}

/// Pure domain scheduling engine: recurrence expansion, unified daily timeline,
/// conflict detection, dynamic free-slot computation, and routine streaks.
class ScheduleEngine {
  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatMinutes(int minutes) {
    final normalized = minutes.clamp(0, 24 * 60 - 1);
    final h24 = normalized ~/ 60;
    final m = normalized % 60;
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    return rem == 0 ? '${hours}h' : '${hours}h ${rem}m';
  }

  /// Checks whether [item] occurs on calendar day [day].
  static bool itemOccursOnDate(ScheduleItem item, DateTime day) {
    final target = dateOnly(day);
    final startDay = dateOnly(item.startTime);
    if (target.isBefore(startDay)) return false;
    if (item.excludedDateKeys.contains(dateKey(target))) return false;

    return switch (item.recurrence) {
      RecurrenceRule.none => isSameDay(target, startDay),
      RecurrenceRule.daily => true,
      RecurrenceRule.weekdays =>
        target.weekday >= DateTime.monday && target.weekday <= DateTime.friday,
      RecurrenceRule.weekly => target.weekday == startDay.weekday,
      RecurrenceRule.monthly => _matchesMonthlyDay(startDay, target),
    };
  }

  static bool _matchesMonthlyDay(DateTime startDay, DateTime target) {
    final daysInTargetMonth = DateTime(target.year, target.month + 1, 0).day;
    final expectedDay = startDay.day > daysInTargetMonth
        ? daysInTargetMonth
        : startDay.day;
    return target.day == expectedDay;
  }

  /// Projects [item] onto [day] preserving its local start time and duration.
  static ({DateTime start, DateTime end}) projectItemToDate(
    ScheduleItem item,
    DateTime day,
  ) {
    final start = DateTime(
      day.year,
      day.month,
      day.day,
      item.startTime.hour,
      item.startTime.minute,
    );
    final end = start.add(item.duration);
    return (start: start, end: end);
  }

  /// Builds the unified chronological list of [TimelineEntry] items for [day].
  /// When [visibleCalendarIds] is provided, only entries belonging to one of
  /// those calendar IDs are included.
  static List<TimelineEntry> entriesForDate({
    required DateTime day,
    required List<ScheduleItem> items,
    required List<Booking> bookings,
    required List<RoutineBlock> routines,
    bool includeCancelledBookings = false,
    Set<String>? visibleCalendarIds,
  }) {
    final key = dateKey(day);
    final entries = <TimelineEntry>[];

    bool isVisible(String calId) =>
        visibleCalendarIds == null || visibleCalendarIds.contains(calId);

    for (final item in items) {
      if (!isVisible(item.calendarId)) continue;
      if (!itemOccursOnDate(item, day)) continue;
      final projected = projectItemToDate(item, day);
      final source = switch (item.kind) {
        ScheduleItemKind.event => TimelineEntrySource.event,
        ScheduleItemKind.memo => TimelineEntrySource.memo,
        ScheduleItemKind.task => TimelineEntrySource.task,
      };
      final subtitleParts = <String>[
        if (item.location.isNotEmpty) item.location,
        if (item.notes.isNotEmpty) item.notes,
        if (item.recurrence != RecurrenceRule.none) item.recurrence.label,
      ];
      entries.add(
        TimelineEntry(
          sourceId: item.id,
          source: source,
          title: item.title,
          subtitle: subtitleParts.isEmpty
              ? item.kind.label
              : subtitleParts.join(' · '),
          startTime: projected.start,
          endTime: projected.end,
          colorTag: item.colorTag,
          dateKey: key,
          calendarId: item.calendarId,
          isAllDay: item.isAllDay,
          isCompleted: item.isCompletedOn(key),
          blocksBookings: item.blocksBookings,
          scheduleItem: item,
        ),
      );
    }

    for (final routine in routines) {
      if (!isVisible(routine.calendarId)) continue;
      if (!routine.occursOn(day)) continue;
      final start = DateTime(
        day.year,
        day.month,
        day.day,
        routine.startMinute ~/ 60,
        routine.startMinute % 60,
      );
      final end = start.add(Duration(minutes: routine.durationMinutes));
      entries.add(
        TimelineEntry(
          sourceId: routine.id,
          source: TimelineEntrySource.routine,
          title: routine.title,
          subtitle: routine.notes.isNotEmpty
              ? '${routine.category} · ${routine.notes}'
              : '${routine.category} · Recurring routine',
          startTime: start,
          endTime: end,
          colorTag: routine.colorTag,
          dateKey: key,
          calendarId: routine.calendarId,
          isCompleted: routine.isCompletedOn(key),
          blocksBookings: routine.blocksBookings,
          statusBadge: routine.blocksBookings ? 'Protected' : null,
          routine: routine,
        ),
      );
    }

    for (final booking in bookings) {
      if (!isVisible(booking.calendarId)) continue;
      if (!isSameDay(booking.startTime, day)) continue;
      if (!includeCancelledBookings &&
          booking.status == BookingStatus.cancelled) {
        continue;
      }
      final subtitleParts = <String>[
        if (booking.withWhom.isNotEmpty) booking.withWhom,
        if (booking.contact.isNotEmpty) booking.contact,
        if (booking.notes.isNotEmpty) booking.notes,
      ];
      entries.add(
        TimelineEntry(
          sourceId: booking.id,
          source: TimelineEntrySource.booking,
          title: booking.title,
          subtitle: subtitleParts.isEmpty ? 'Booking' : subtitleParts.join(' · '),
          startTime: booking.startTime,
          endTime: booking.endTime,
          colorTag: booking.colorTag,
          dateKey: key,
          calendarId: booking.calendarId,
          isCompleted: booking.status == BookingStatus.completed,
          blocksBookings: booking.status.occupiesCalendar,
          statusBadge: booking.status.label,
          booking: booking,
        ),
      );
    }

    entries.sort((a, b) {
      if (a.isAllDay != b.isAllDay) return a.isAllDay ? -1 : 1;
      final startCmp = a.startTime.compareTo(b.startTime);
      if (startCmp != 0) return startCmp;
      return a.endTime.compareTo(b.endTime);
    });

    return entries;
  }

  /// Summarizes memos, tasks, events, and bookings on [day].
  static DaySummary summarizeDay({
    required DateTime day,
    required List<ScheduleItem> items,
    required List<Booking> bookings,
    required List<RoutineBlock> routines,
    Set<String>? visibleCalendarIds,
  }) {
    final entries = entriesForDate(
      day: day,
      items: items,
      bookings: bookings,
      routines: routines,
      visibleCalendarIds: visibleCalendarIds,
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
  }

  /// Finds existing timeline commitments that overlap `[start, end)`.
  static List<TimelineEntry> findConflicts({
    required DateTime start,
    required DateTime end,
    required List<ScheduleItem> items,
    required List<Booking> bookings,
    required List<RoutineBlock> routines,
    String? excludeSourceId,
  }) {
    final dayEntries = entriesForDate(
      day: start,
      items: items,
      bookings: bookings,
      routines: routines,
    );

    return dayEntries.where((entry) {
      if (entry.isAllDay) return false;
      if (entry.source == TimelineEntrySource.task) return false;
      if (excludeSourceId != null && entry.sourceId == excludeSourceId) {
        return false;
      }
      return _rangesOverlap(start, end, entry.startTime, entry.endTime);
    }).toList();
  }

  /// Generates conflict-free bookable [TimeSlot]s for [durationMinutes] on [day].
  ///
  /// Automatically respects [availability] working days, hours, buffer time,
  /// existing non-cancelled bookings, personal events, and protected focus blocks.
  static List<TimeSlot> computeAvailableSlots({
    required DateTime day,
    required int durationMinutes,
    required AvailabilitySettings availability,
    required List<ScheduleItem> items,
    required List<Booking> bookings,
    required List<RoutineBlock> routines,
    DateTime? nowOverride,
  }) {
    if (!availability.workingDays.contains(day.weekday)) {
      return const <TimeSlot>[];
    }

    final safeDuration = durationMinutes.clamp(15, 12 * 60);
    final busyWindows = <({DateTime start, DateTime end})>[];
    final dayEntries = entriesForDate(
      day: day,
      items: items,
      bookings: bookings,
      routines: routines,
    );

    for (final entry in dayEntries) {
      if (entry.isAllDay || !entry.blocksBookings) continue;
      if (entry.source == TimelineEntrySource.task) continue;
      final buffer = entry.source == TimelineEntrySource.booking
          ? Duration(minutes: availability.bufferMinutes)
          : Duration.zero;
      busyWindows.add((
        start: entry.startTime.subtract(buffer),
        end: entry.endTime.add(buffer),
      ));
    }

    final now = nowOverride ?? DateTime.now();
    final step = availability.slotIntervalMinutes.clamp(15, 120);
    final slots = <TimeSlot>[];

    for (
      var minute = availability.startMinute;
      minute + safeDuration <= availability.endMinute;
      minute += step
    ) {
      final candidateStart = DateTime(
        day.year,
        day.month,
        day.day,
        minute ~/ 60,
        minute % 60,
      );
      final candidateEnd = candidateStart.add(
        Duration(minutes: safeDuration),
      );

      if (isSameDay(day, now) && candidateStart.isBefore(now)) {
        continue;
      }

      final hasConflict = busyWindows.any(
        (busy) => _rangesOverlap(
          candidateStart,
          candidateEnd,
          busy.start,
          busy.end,
        ),
      );

      if (!hasConflict) {
        slots.add(TimeSlot(startTime: candidateStart, endTime: candidateEnd));
      }
    }

    return slots;
  }

  /// Counts consecutive scheduled occurrences completed for [routine] ending on [referenceDay].
  static int computeRoutineStreak(
    RoutineBlock routine, {
    DateTime? referenceDay,
  }) {
    final hasDays = routine.frequency == RoutineFrequency.weekly
        ? routine.weekdays.isNotEmpty
        : routine.monthDays.isNotEmpty;
    if (!hasDays) return 0;

    final today = dateOnly(referenceDay ?? DateTime.now());
    var streak = 0;
    var cursor = today;

    if (routine.matchesRecurrencePattern(cursor) &&
        !routine.isCompletedOn(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final maxLookbackDays = routine.frequency == RoutineFrequency.monthly
        ? 366
        : 90;
    for (var i = 0; i < maxLookbackDays; i++) {
      if (routine.matchesRecurrencePattern(cursor)) {
        if (routine.isCompletedOn(dateKey(cursor))) {
          streak++;
        } else {
          break;
        }
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  static bool _rangesOverlap(
    DateTime aStart,
    DateTime aEnd,
    DateTime bStart,
    DateTime bEnd,
  ) {
    return aStart.isBefore(bEnd) && bStart.isBefore(aEnd);
  }
}
