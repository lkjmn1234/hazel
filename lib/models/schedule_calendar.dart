import '../theme/hazel_theme.dart';

/// A user-manageable calendar layer (e.g. Personal, Work, Family, Health)
/// that can be independently shown or hidden across Today and Calendar views.
class ScheduleCalendar {
  const ScheduleCalendar({
    required this.id,
    required this.name,
    required this.colorTag,
    this.isVisible = true,
  });

  static const String defaultPersonalId = 'cal-personal';
  static const String defaultWorkId = 'cal-work';
  static const String defaultFamilyId = 'cal-family';
  static const String defaultHealthId = 'cal-health';

  final String id;
  final String name;
  final HazelColorTag colorTag;
  final bool isVisible;

  ScheduleCalendar copyWith({
    String? id,
    String? name,
    HazelColorTag? colorTag,
    bool? isVisible,
  }) {
    return ScheduleCalendar(
      id: id ?? this.id,
      name: name ?? this.name,
      colorTag: colorTag ?? this.colorTag,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'colorTag': colorTag.name,
      'isVisible': isVisible,
    };
  }

  factory ScheduleCalendar.fromJson(Map<String, dynamic> json) {
    return ScheduleCalendar(
      id: json['id'] as String,
      name: json['name'] as String,
      colorTag: HazelColorTag.fromName(json['colorTag'] as String?),
      isVisible: json['isVisible'] as bool? ?? true,
    );
  }

  static List<ScheduleCalendar> defaults({bool traditionalChinese = false}) {
    if (traditionalChinese) {
      return const <ScheduleCalendar>[
        ScheduleCalendar(
          id: defaultPersonalId,
          name: '個人',
          colorTag: HazelColorTag.pink,
        ),
        ScheduleCalendar(
          id: defaultWorkId,
          name: '工作',
          colorTag: HazelColorTag.blue,
        ),
        ScheduleCalendar(
          id: defaultFamilyId,
          name: '家庭',
          colorTag: HazelColorTag.orange,
        ),
        ScheduleCalendar(
          id: defaultHealthId,
          name: '健康',
          colorTag: HazelColorTag.green,
        ),
      ];
    }
    return const <ScheduleCalendar>[
      ScheduleCalendar(
        id: defaultPersonalId,
        name: 'Personal',
        colorTag: HazelColorTag.pink,
      ),
      ScheduleCalendar(
        id: defaultWorkId,
        name: 'Work',
        colorTag: HazelColorTag.blue,
      ),
      ScheduleCalendar(
        id: defaultFamilyId,
        name: 'Family',
        colorTag: HazelColorTag.orange,
      ),
      ScheduleCalendar(
        id: defaultHealthId,
        name: 'Health',
        colorTag: HazelColorTag.green,
      ),
    ];
  }
}
