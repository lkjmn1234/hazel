import '../theme/hazel_theme.dart';
import 'schedule_calendar.dart';

/// Category of a personal calendar item, memo, or task.
enum ScheduleItemKind {
  event('Event'),
  memo('Memo'),
  task('Task');

  const ScheduleItemKind(this.label);
  final String label;

  static ScheduleItemKind fromName(String? value) {
    if (value == 'timeBlock') return ScheduleItemKind.memo;
    return ScheduleItemKind.values.firstWhere(
      (kind) => kind.name == value,
      orElse: () => ScheduleItemKind.event,
    );
  }
}

/// Recurrence cadence for personal events, tasks, and time blocks.
enum RecurrenceRule {
  none('Does not repeat'),
  daily('Every day'),
  weekdays('Weekdays (Mon–Fri)'),
  weekly('Every week'),
  monthly('Every month');

  const RecurrenceRule(this.label);
  final String label;

  static RecurrenceRule fromName(String? value) {
    return RecurrenceRule.values.firstWhere(
      (rule) => rule.name == value,
      orElse: () => RecurrenceRule.none,
    );
  }
}

/// Reminder lead time before a scheduled item begins.
enum ReminderLead {
  none('None', null),
  atTime('At time of event', 0),
  fiveMin('5 minutes before', 5),
  fifteenMin('15 minutes before', 15),
  thirtyMin('30 minutes before', 30),
  oneHour('1 hour before', 60);

  const ReminderLead(this.label, this.minutesBefore);
  final String label;
  final int? minutesBefore;

  static ReminderLead fromName(String? value) {
    return ReminderLead.values.firstWhere(
      (lead) => lead.name == value,
      orElse: () => ReminderLead.fifteenMin,
    );
  }
}

/// A personal calendar event, dedicated focus time block, or scheduled task.
class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.startTime,
    required this.endTime,
    this.isAllDay = false,
    this.notes = '',
    this.location = '',
    this.colorTag = HazelColorTag.blue,
    this.calendarId = ScheduleCalendar.defaultPersonalId,
    this.recurrence = RecurrenceRule.none,
    this.reminder = ReminderLead.fifteenMin,
    this.blocksBookings = true,
    this.completedDateKeys = const <String>[],
    this.excludedDateKeys = const <String>[],
  });

  final String id;
  final String title;
  final ScheduleItemKind kind;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final String notes;
  final String location;
  final HazelColorTag colorTag;
  final String calendarId;
  final RecurrenceRule recurrence;
  final ReminderLead reminder;
  final bool blocksBookings;

  /// Date keys (`yyyy-MM-dd`) on which this item/task was marked completed.
  final List<String> completedDateKeys;

  /// Date keys (`yyyy-MM-dd`) skipped when clearing a single day/week of a recurring item.
  final List<String> excludedDateKeys;

  Duration get duration => endTime.difference(startTime);

  int get durationMinutes => duration.inMinutes.clamp(15, 24 * 60);

  bool isCompletedOn(String dateKey) => completedDateKeys.contains(dateKey);

  ScheduleItem copyWith({
    String? id,
    String? title,
    ScheduleItemKind? kind,
    DateTime? startTime,
    DateTime? endTime,
    bool? isAllDay,
    String? notes,
    String? location,
    HazelColorTag? colorTag,
    String? calendarId,
    RecurrenceRule? recurrence,
    ReminderLead? reminder,
    bool? blocksBookings,
    List<String>? completedDateKeys,
    List<String>? excludedDateKeys,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAllDay: isAllDay ?? this.isAllDay,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      colorTag: colorTag ?? this.colorTag,
      calendarId: calendarId ?? this.calendarId,
      recurrence: recurrence ?? this.recurrence,
      reminder: reminder ?? this.reminder,
      blocksBookings: blocksBookings ?? this.blocksBookings,
      completedDateKeys: completedDateKeys ?? this.completedDateKeys,
      excludedDateKeys: excludedDateKeys ?? this.excludedDateKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'kind': kind.name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'isAllDay': isAllDay,
      'notes': notes,
      'location': location,
      'colorTag': colorTag.name,
      'calendarId': calendarId,
      'recurrence': recurrence.name,
      'reminder': reminder.name,
      'blocksBookings': blocksBookings,
      'completedDateKeys': completedDateKeys,
      'excludedDateKeys': excludedDateKeys,
    };
  }

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id'] as String,
      title: json['title'] as String,
      kind: ScheduleItemKind.fromName(json['kind'] as String?),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      isAllDay: json['isAllDay'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      location: json['location'] as String? ?? '',
      colorTag: HazelColorTag.fromName(json['colorTag'] as String?),
      calendarId:
          json['calendarId'] as String? ?? ScheduleCalendar.defaultPersonalId,
      recurrence: RecurrenceRule.fromName(json['recurrence'] as String?),
      reminder: ReminderLead.fromName(json['reminder'] as String?),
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
