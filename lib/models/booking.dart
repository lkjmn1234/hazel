import '../theme/hazel_theme.dart';
import 'schedule_calendar.dart';

/// Lifecycle status of a scheduled booking or reservation.
enum BookingStatus {
  confirmed('Confirmed'),
  pending('Pending'),
  completed('Completed'),
  cancelled('Cancelled');

  const BookingStatus(this.label);
  final String label;

  bool get occupiesCalendar =>
      this == BookingStatus.confirmed || this == BookingStatus.pending;

  static BookingStatus fromName(String? value) {
    return BookingStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => BookingStatus.confirmed,
    );
  }
}

/// Weekly availability rules controlling conflict-free booking windows.
class AvailabilitySettings {
  const AvailabilitySettings({
    this.workingDays = const <int>[1, 2, 3, 4, 5],
    this.startMinute = 9 * 60,
    this.endMinute = 17 * 60,
    this.bufferMinutes = 15,
    this.slotIntervalMinutes = 30,
  });

  /// ISO weekday numbers: 1 = Monday ... 7 = Sunday.
  final List<int> workingDays;

  /// Minutes since midnight when bookable hours start (default 9:00 AM = 540).
  final int startMinute;

  /// Minutes since midnight when bookable hours end (default 5:00 PM = 1020).
  final int endMinute;

  /// Recovery buffer enforced around bookings (in minutes).
  final int bufferMinutes;

  /// Step interval between selectable slot start times (in minutes).
  final int slotIntervalMinutes;

  AvailabilitySettings copyWith({
    List<int>? workingDays,
    int? startMinute,
    int? endMinute,
    int? bufferMinutes,
    int? slotIntervalMinutes,
  }) {
    return AvailabilitySettings(
      workingDays: workingDays ?? this.workingDays,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      bufferMinutes: bufferMinutes ?? this.bufferMinutes,
      slotIntervalMinutes: slotIntervalMinutes ?? this.slotIntervalMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'workingDays': workingDays,
      'startMinute': startMinute,
      'endMinute': endMinute,
      'bufferMinutes': bufferMinutes,
      'slotIntervalMinutes': slotIntervalMinutes,
    };
  }

  factory AvailabilitySettings.fromJson(Map<String, dynamic> json) {
    return AvailabilitySettings(
      workingDays: (json['workingDays'] as List<dynamic>? ?? [1, 2, 3, 4, 5])
          .map((e) => e as int)
          .toList(),
      startMinute: json['startMinute'] as int? ?? 9 * 60,
      endMinute: json['endMinute'] as int? ?? 17 * 60,
      bufferMinutes: json['bufferMinutes'] as int? ?? 15,
      slotIntervalMinutes: json['slotIntervalMinutes'] as int? ?? 30,
    );
  }
}

/// Any scheduled booking, reservation, or appointment (e.g. dentist, restaurant,
/// salon, studio room, meeting) entered freely by the user.
class Booking {
  const Booking({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.withWhom = '',
    this.contact = '',
    this.notes = '',
    this.status = BookingStatus.confirmed,
    this.colorTag = HazelColorTag.pink,
    this.calendarId = ScheduleCalendar.defaultPersonalId,
  });

  final String id;

  /// Free-text booking title (e.g. "Dentist Checkup", "Dinner Reservation").
  final String title;

  /// Optional person, venue, clinic, or place associated with the booking.
  final String withWhom;

  /// Optional phone number, email, or address.
  final String contact;

  final DateTime startTime;
  final DateTime endTime;
  final String notes;
  final BookingStatus status;
  final HazelColorTag colorTag;
  final String calendarId;

  int get durationMinutes => endTime.difference(startTime).inMinutes;

  Booking copyWith({
    String? id,
    String? title,
    String? withWhom,
    String? contact,
    DateTime? startTime,
    DateTime? endTime,
    String? notes,
    BookingStatus? status,
    HazelColorTag? colorTag,
    String? calendarId,
  }) {
    return Booking(
      id: id ?? this.id,
      title: title ?? this.title,
      withWhom: withWhom ?? this.withWhom,
      contact: contact ?? this.contact,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      colorTag: colorTag ?? this.colorTag,
      calendarId: calendarId ?? this.calendarId,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'withWhom': withWhom,
      'contact': contact,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'notes': notes,
      'status': status.name,
      'colorTag': colorTag.name,
      'calendarId': calendarId,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    // Backwards-compatible migration from earlier client-booking snapshots.
    final title =
        (json['title'] as String?) ??
        (json['serviceName'] as String?) ??
        'Booking';
    final withWhom =
        (json['withWhom'] as String?) ??
        (json['clientName'] as String?) ??
        '';
    final contact =
        (json['contact'] as String?) ??
        (json['clientContact'] as String?) ??
        '';

    return Booking(
      id: json['id'] as String,
      title: title,
      withWhom: withWhom,
      contact: contact,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      notes: json['notes'] as String? ?? '',
      status: BookingStatus.fromName(json['status'] as String?),
      colorTag: HazelColorTag.fromName(json['colorTag'] as String?),
      calendarId:
          json['calendarId'] as String? ?? ScheduleCalendar.defaultPersonalId,
    );
  }
}

/// A selectable open time slot calculated by [ScheduleEngine].
class TimeSlot {
  const TimeSlot({
    required this.startTime,
    required this.endTime,
  });

  final DateTime startTime;
  final DateTime endTime;
}
