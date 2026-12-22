import '../theme/hazel_theme.dart';
import 'schedule_calendar.dart';

/// Cadence for a recurring [RoutineBlock]: specific weekdays or specific days of each month.
enum RoutineFrequency {
  weekly,
  monthly;

  static RoutineFrequency fromName(String? value) {
    return RoutineFrequency.values.firstWhere(
      (freq) => freq.name == value,
      orElse: () => RoutineFrequency.weekly,
    );
  }
}

/// A recurring time block or routine scheduled either by weekdays (Mon–Sun)
/// or by specific calendar days of each month (1–31).
class RoutineBlock {
  const RoutineBlock({
    required this.id,
    required this.title,
    required this.startMinute,
    required this.durationMinutes,
    this.frequency = RoutineFrequency.weekly,
    this.weekdays = const <int>[1, 2, 3, 4, 5],
    this.monthDays = const <int>[1],
    this.category = 'Routine',
    this.notes = '',
    this.colorTag = HazelColorTag.indigo,
    this.calendarId = ScheduleCalendar.defaultPersonalId,
    this.isEnabled = true,
    this.blocksBookings = true,
    this.completedDateKeys = const <String>[],
    this.excludedDateKeys = const <String>[],
  });

  final String id;
  final String title;

  /// Start time expressed as minutes since midnight (e.g., 9:30 AM = 570).
  final int startMinute;

  /// Duration in minutes.
  final int durationMinutes;

  /// Whether this routine repeats on selected [weekdays] or selected [monthDays].
  final RoutineFrequency frequency;

  /// ISO weekday numbers: 1 = Monday ... 7 = Sunday (used when [frequency] is weekly).
  final List<int> weekdays;

  /// Calendar days of the month: 1 ... 31 (used when [frequency] is monthly).
  /// Days greater than a shorter month's length (e.g. 31 in Feb) match the last day.
  final List<int> monthDays;

  final String category;
  final String notes;
  final HazelColorTag colorTag;
  final String calendarId;
  final bool isEnabled;

  /// When true, open booking slots will never overlap this routine.
  final bool blocksBookings;

  /// Date keys (`yyyy-MM-dd`) where the user completed this routine.
  final List<String> completedDateKeys;

  /// Date keys (`yyyy-MM-dd`) skipped when clearing a specific day or week.
  final List<String> excludedDateKeys;

  int get endMinute => startMinute + durationMinutes;

  /// Whether [date] matches the routine's recurrence pattern (ignoring enabled/exclusions).
  bool matchesRecurrencePattern(DateTime date) {
    if (frequency == RoutineFrequency.weekly) {
      return weekdays.contains(date.weekday);
    }
    if (monthDays.isEmpty) return false;
    if (monthDays.contains(date.day)) return true;
    final daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    return date.day == daysInMonth && monthDays.any((d) => d > daysInMonth);
  }

  bool occursOn(DateTime date) {
    if (!isEnabled || !matchesRecurrencePattern(date)) return false;
    final key =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return !excludedDateKeys.contains(key);
  }

  bool isCompletedOn(String dateKey) => completedDateKeys.contains(dateKey);

  RoutineBlock copyWith({
    String? id,
    String? title,
    int? startMinute,
    int? durationMinutes,
    RoutineFrequency? frequency,
    List<int>? weekdays,
    List<int>? monthDays,
    String? category,
    String? notes,
    HazelColorTag? colorTag,
    String? calendarId,
    bool? isEnabled,
    bool? blocksBookings,
    List<String>? completedDateKeys,
    List<String>? excludedDateKeys,
  }) {
    return RoutineBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      frequency: frequency ?? this.frequency,
      weekdays: weekdays ?? this.weekdays,
      monthDays: monthDays ?? this.monthDays,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      colorTag: colorTag ?? this.colorTag,
      calendarId: calendarId ?? this.calendarId,
      isEnabled: isEnabled ?? this.isEnabled,
      blocksBookings: blocksBookings ?? this.blocksBookings,
      completedDateKeys: completedDateKeys ?? this.completedDateKeys,
      excludedDateKeys: excludedDateKeys ?? this.excludedDateKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'startMinute': startMinute,
      'durationMinutes': durationMinutes,
      'frequency': frequency.name,
      'weekdays': weekdays,
      'monthDays': monthDays,
      'category': category,
      'notes': notes,
      'colorTag': colorTag.name,
      'calendarId': calendarId,
      'isEnabled': isEnabled,
      'blocksBookings': blocksBookings,
      'completedDateKeys': completedDateKeys,
      'excludedDateKeys': excludedDateKeys,
    };
  }

  factory RoutineBlock.fromJson(Map<String, dynamic> json) {
    return RoutineBlock(
      id: json['id'] as String,
      title: json['title'] as String,
      startMinute: json['startMinute'] as int? ?? 9 * 60,
      durationMinutes: json['durationMinutes'] as int? ?? 60,
      frequency: RoutineFrequency.fromName(json['frequency'] as String?),
      weekdays: (json['weekdays'] as List<dynamic>? ?? [1, 2, 3, 4, 5])
          .map((e) => e as int)
          .toList(),
      monthDays: (json['monthDays'] as List<dynamic>? ?? [1])
          .map((e) => e as int)
          .toList(),
      category: json['category'] as String? ?? 'Routine',
      notes: json['notes'] as String? ?? '',
      colorTag: HazelColorTag.fromName(json['colorTag'] as String?),
      calendarId:
          json['calendarId'] as String? ?? ScheduleCalendar.defaultPersonalId,
      isEnabled: json['isEnabled'] as bool? ?? true,
      blocksBookings: json['blocksBookings'] as bool? ?? true,
      completedDateKeys: (json['completedDateKeys'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      excludedDateKeys: (json['excludedDateKeys'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
