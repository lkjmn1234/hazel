import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n_helpers.dart';
import '../models/booking.dart';
import '../models/routine.dart';
import '../models/schedule_calendar.dart';
import '../models/schedule_item.dart';
import '../theme/hazel_theme.dart';
import 'schedule_engine.dart';

/// Scope of the most recent bulk clear operation so it can be undone cleanly.
enum ClearBackupScope {
  day,
  week,
  all;

  static ClearBackupScope fromName(String? value) {
    return ClearBackupScope.values.firstWhere(
      (scope) => scope.name == value,
      orElse: () => ClearBackupScope.day,
    );
  }
}

/// Persisted backup created immediately before Clear Day / Clear Week / Clear All.
class ScheduleBackup {
  const ScheduleBackup({
    required this.scope,
    required this.targetDate,
    required this.items,
    required this.bookings,
    required this.routines,
  });

  final ClearBackupScope scope;
  final DateTime targetDate;
  final List<ScheduleItem> items;
  final List<Booking> bookings;
  final List<RoutineBlock> routines;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'scope': scope.name,
      'targetDate': targetDate.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'bookings': bookings.map((e) => e.toJson()).toList(),
      'routines': routines.map((e) => e.toJson()).toList(),
    };
  }

  factory ScheduleBackup.fromJson(Map<String, dynamic> json) {
    return ScheduleBackup(
      scope: ClearBackupScope.fromName(json['scope'] as String?),
      targetDate: DateTime.parse(json['targetDate'] as String),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      bookings: (json['bookings'] as List<dynamic>? ?? [])
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList(),
      routines: (json['routines'] as List<dynamic>? ?? [])
          .map((e) => RoutineBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Complete persisted snapshot of Hazel's local offline-first data.
class HazelSnapshot {
  const HazelSnapshot({
    required this.items,
    required this.bookings,
    required this.routines,
    required this.availability,
    required this.themeMode,
    required this.defaultReminder,
    this.calendars = const <ScheduleCalendar>[],
    this.localeMode = HazelLocaleMode.system,
    this.lastClearBackup,
  });

  final List<ScheduleItem> items;
  final List<Booking> bookings;
  final List<RoutineBlock> routines;
  final List<ScheduleCalendar> calendars;
  final AvailabilitySettings availability;
  final HazelThemeMode themeMode;
  final ReminderLead defaultReminder;
  final HazelLocaleMode localeMode;
  final ScheduleBackup? lastClearBackup;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'version': 4,
      'items': items.map((e) => e.toJson()).toList(),
      'bookings': bookings.map((e) => e.toJson()).toList(),
      'routines': routines.map((e) => e.toJson()).toList(),
      'calendars': calendars.map((e) => e.toJson()).toList(),
      'availability': availability.toJson(),
      'themeMode': themeMode.name,
      'defaultReminder': defaultReminder.name,
      'localeMode': localeMode.name,
      if (lastClearBackup != null) 'lastClearBackup': lastClearBackup!.toJson(),
    };
  }

  factory HazelSnapshot.fromJson(Map<String, dynamic> json) {
    final localeMode = HazelLocaleMode.fromName(json['localeMode'] as String?);
    final rawCalendars = (json['calendars'] as List<dynamic>? ?? [])
        .map((e) => ScheduleCalendar.fromJson(e as Map<String, dynamic>))
        .toList();
    return HazelSnapshot(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      bookings: (json['bookings'] as List<dynamic>? ?? [])
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList(),
      routines: (json['routines'] as List<dynamic>? ?? [])
          .map((e) => RoutineBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      calendars: rawCalendars.isNotEmpty
          ? rawCalendars
          : ScheduleCalendar.defaults(
              traditionalChinese: localeMode == HazelLocaleMode.zhHant,
            ),
      availability: json['availability'] is Map<String, dynamic>
          ? AvailabilitySettings.fromJson(
              json['availability'] as Map<String, dynamic>,
            )
          : const AvailabilitySettings(),
      themeMode: HazelThemeMode.fromName(json['themeMode'] as String?),
      defaultReminder: ReminderLead.fromName(
        json['defaultReminder'] as String?,
      ),
      localeMode: localeMode,
      lastClearBackup: json['lastClearBackup'] is Map<String, dynamic>
          ? ScheduleBackup.fromJson(
              json['lastClearBackup'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

/// Offline-first local storage backed by [SharedPreferences].
class LocalStorageService {
  LocalStorageService(this._prefs);

  static const String storageKey = 'hazel_schedule_snapshot_v1';

  final SharedPreferences _prefs;

  HazelSnapshot? load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return HazelSnapshot.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(HazelSnapshot snapshot) async {
    final encoded = jsonEncode(snapshot.toJson());
    await _prefs.setString(storageKey, encoded);
  }

  Future<void> clear() async {
    await _prefs.remove(storageKey);
  }

  /// Creates realistic, immediately useful seed data anchored to [anchorDate].
  static HazelSnapshot createSampleSnapshot({
    DateTime? anchorDate,
    bool traditionalChinese = false,
  }) {
    final now = anchorDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));

    final todayKey = ScheduleEngine.dateKey(today);
    final yesterdayKey = ScheduleEngine.dateKey(yesterday);
    final twoDaysAgoKey = ScheduleEngine.dateKey(twoDaysAgo);

    if (traditionalChinese) {
      return _createTraditionalChineseSample(
        today: today,
        yesterday: yesterday,
        tomorrow: tomorrow,
        dayAfter: dayAfter,
        todayKey: todayKey,
        yesterdayKey: yesterdayKey,
        twoDaysAgoKey: twoDaysAgoKey,
      );
    }

    final routines = <RoutineBlock>[
      RoutineBlock(
        id: 'rtn-morning',
        title: 'Morning Planning & Espresso',
        startMinute: 8 * 60,
        durationMinutes: 30,
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        category: 'Routine',
        notes: 'Review top 3 priorities and inbox triage',
        colorTag: HazelColorTag.hazel,
        calendarId: ScheduleCalendar.defaultPersonalId,
        blocksBookings: true,
        completedDateKeys: [twoDaysAgoKey, yesterdayKey, todayKey],
      ),
      RoutineBlock(
        id: 'rtn-deep-work',
        title: 'Deep Work Block',
        startMinute: 9 * 60 + 30,
        durationMinutes: 90,
        weekdays: const [1, 2, 3, 4, 5],
        category: 'Memo',
        notes: 'No notifications · Protected from overlapping bookings',
        colorTag: HazelColorTag.indigo,
        calendarId: ScheduleCalendar.defaultWorkId,
        blocksBookings: true,
        completedDateKeys: [twoDaysAgoKey, yesterdayKey],
      ),
      RoutineBlock(
        id: 'rtn-movement',
        title: 'Midday Walk & Recharge',
        startMinute: 12 * 60 + 30,
        durationMinutes: 45,
        weekdays: const [1, 2, 3, 4, 5],
        category: 'Wellness',
        notes: 'Step outside away from screens',
        colorTag: HazelColorTag.green,
        calendarId: ScheduleCalendar.defaultHealthId,
        blocksBookings: true,
        completedDateKeys: [yesterdayKey],
      ),
      RoutineBlock(
        id: 'rtn-shutdown',
        title: 'Daily Wrap-Up',
        startMinute: 17 * 60 + 15,
        durationMinutes: 30,
        weekdays: const [1, 2, 3, 4, 5],
        category: 'Routine',
        notes: 'Log progress & prep tomorrow’s time blocks',
        colorTag: HazelColorTag.orange,
        calendarId: ScheduleCalendar.defaultPersonalId,
        blocksBookings: false,
        completedDateKeys: [yesterdayKey],
      ),
      RoutineBlock(
        id: 'rtn-monthly-bills',
        title: 'Monthly Budget & Bills',
        startMinute: 18 * 60,
        durationMinutes: 45,
        frequency: RoutineFrequency.monthly,
        monthDays: <int>{1, 15, today.day}.toList()..sort(),
        category: 'Admin',
        notes: 'Review subscriptions, invoices, and monthly savings',
        colorTag: HazelColorTag.pink,
        calendarId: ScheduleCalendar.defaultFamilyId,
        blocksBookings: false,
      ),
    ];

    final items = <ScheduleItem>[
      ScheduleItem(
        id: 'itm-sync',
        title: 'Product Roadmap Sync',
        kind: ScheduleItemKind.event,
        startTime: DateTime(today.year, today.month, today.day, 11, 30),
        endTime: DateTime(today.year, today.month, today.day, 12, 15),
        location: 'FaceTime · Design Team',
        notes: 'Align on Q1 iOS release milestones.',
        colorTag: HazelColorTag.blue,
        calendarId: ScheduleCalendar.defaultWorkId,
        reminder: ReminderLead.fifteenMin,
      ),
      ScheduleItem(
        id: 'itm-memo-1',
        title: 'Release Checklist Memo',
        kind: ScheduleItemKind.memo,
        startTime: DateTime(today.year, today.month, today.day, 9, 0),
        endTime: DateTime(today.year, today.month, today.day, 9, 30),
        isAllDay: true,
        blocksBookings: false,
        notes: 'Double-check iOS icons, TestFlight notes, and localized strings before upload.',
        colorTag: HazelColorTag.pink,
        calendarId: ScheduleCalendar.defaultWorkId,
        reminder: ReminderLead.none,
      ),
      ScheduleItem(
        id: 'itm-task-1',
        title: 'Send proposal deck to Maya',
        kind: ScheduleItemKind.task,
        startTime: DateTime(today.year, today.month, today.day, 13, 30),
        endTime: DateTime(today.year, today.month, today.day, 14, 0),
        notes: 'Attach revised sprint estimate.',
        colorTag: HazelColorTag.orange,
        calendarId: ScheduleCalendar.defaultWorkId,
        blocksBookings: false,
      ),
      ScheduleItem(
        id: 'itm-task-2',
        title: 'Confirm Friday studio availability',
        kind: ScheduleItemKind.task,
        startTime: DateTime(today.year, today.month, today.day, 16, 45),
        endTime: DateTime(today.year, today.month, today.day, 17, 15),
        colorTag: HazelColorTag.green,
        calendarId: ScheduleCalendar.defaultPersonalId,
        blocksBookings: false,
        completedDateKeys: [todayKey],
      ),
      ScheduleItem(
        id: 'itm-tomorrow-coffee',
        title: 'Coffee with Daniel',
        kind: ScheduleItemKind.event,
        startTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 11, 30),
        endTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 12, 15),
        location: 'Blue Bottle Coffee',
        colorTag: HazelColorTag.hazel,
        calendarId: ScheduleCalendar.defaultPersonalId,
      ),
      ScheduleItem(
        id: 'itm-dayafter-memo',
        title: 'Weekly Notes & Memo',
        kind: ScheduleItemKind.memo,
        startTime: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 14, 0),
        endTime: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 14, 30),
        isAllDay: true,
        blocksBookings: false,
        notes: 'Review upcoming bookings and outline next week’s priorities.',
        colorTag: HazelColorTag.indigo,
        calendarId: ScheduleCalendar.defaultWorkId,
        recurrence: RecurrenceRule.weekly,
      ),
    ];

    final bookings = <Booking>[
      Booking(
        id: 'bk-1',
        title: 'Dentist Checkup',
        withWhom: 'Smile Dental Clinic',
        contact: '02-2771-8800',
        startTime: DateTime(today.year, today.month, today.day, 14, 0),
        endTime: DateTime(today.year, today.month, today.day, 15, 0),
        notes: 'Semi-annual cleaning · Arrive 10 minutes early.',
        status: BookingStatus.confirmed,
        colorTag: HazelColorTag.green,
        calendarId: ScheduleCalendar.defaultHealthId,
      ),
      Booking(
        id: 'bk-2',
        title: 'Dinner Reservation',
        withWhom: 'Osteria Bistro · Table for 2',
        contact: 'Confirmed #A408',
        startTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 14, 0),
        endTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 15, 0),
        notes: 'Window seat requested.',
        status: BookingStatus.confirmed,
        colorTag: HazelColorTag.orange,
        calendarId: ScheduleCalendar.defaultFamilyId,
      ),
      Booking(
        id: 'bk-3',
        title: 'Haircut & Styling',
        withWhom: 'Atelier Hair Studio',
        contact: 'Stylist: Chloe',
        startTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          15,
          0,
        ),
        endTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          15,
          45,
        ),
        notes: 'Trim + treatment.',
        status: BookingStatus.completed,
        colorTag: HazelColorTag.pink,
        calendarId: ScheduleCalendar.defaultPersonalId,
      ),
    ];

    return HazelSnapshot(
      items: items,
      bookings: bookings,
      routines: routines,
      calendars: ScheduleCalendar.defaults(),
      availability: const AvailabilitySettings(),
      themeMode: HazelThemeMode.system,
      defaultReminder: ReminderLead.fifteenMin,
    );
  }

  static HazelSnapshot _createTraditionalChineseSample({
    required DateTime today,
    required DateTime yesterday,
    required DateTime tomorrow,
    required DateTime dayAfter,
    required String todayKey,
    required String yesterdayKey,
    required String twoDaysAgoKey,
  }) {
    final routines = <RoutineBlock>[
      RoutineBlock(
        id: 'rtn-morning',
        title: '晨間規劃與手沖咖啡',
        startMinute: 8 * 60,
        durationMinutes: 30,
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        category: 'Routine',
        notes: '確認今日三項核心目標並整理收件匣',
        colorTag: HazelColorTag.hazel,
        calendarId: ScheduleCalendar.defaultPersonalId,
        blocksBookings: true,
        completedDateKeys: [twoDaysAgoKey, yesterdayKey, todayKey],
      ),
      RoutineBlock(
        id: 'rtn-deep-work',
        title: '上午深度工作',
        startMinute: 9 * 60 + 30,
        durationMinutes: 90,
        weekdays: const [1, 2, 3, 4, 5],
        category: 'Memo',
        notes: '關閉通知 · 自動阻擋重疊預約',
        colorTag: HazelColorTag.indigo,
        calendarId: ScheduleCalendar.defaultWorkId,
        blocksBookings: true,
        completedDateKeys: [twoDaysAgoKey, yesterdayKey],
      ),
      RoutineBlock(
        id: 'rtn-movement',
        title: '午間散步與伸展',
        startMinute: 12 * 60 + 30,
        durationMinutes: 45,
        weekdays: const [1, 2, 3, 4, 5],
        category: 'Wellness',
        notes: '離開螢幕放鬆充電',
        colorTag: HazelColorTag.green,
        calendarId: ScheduleCalendar.defaultHealthId,
        blocksBookings: true,
        completedDateKeys: [yesterdayKey],
      ),
      RoutineBlock(
        id: 'rtn-shutdown',
        title: '每日收尾與明日排程',
        startMinute: 17 * 60 + 15,
        durationMinutes: 30,
        weekdays: const [1, 2, 3, 4, 5],
        category: 'Routine',
        notes: '記錄進度並預先安排明天專注區塊',
        colorTag: HazelColorTag.orange,
        calendarId: ScheduleCalendar.defaultPersonalId,
        blocksBookings: false,
        completedDateKeys: [yesterdayKey],
      ),
      RoutineBlock(
        id: 'rtn-monthly-bills',
        title: '每月帳單與預算整理',
        startMinute: 18 * 60,
        durationMinutes: 45,
        frequency: RoutineFrequency.monthly,
        monthDays: <int>{1, 15, today.day}.toList()..sort(),
        category: 'Admin',
        notes: '檢查固定帳單、訂閱項目與當月收支',
        colorTag: HazelColorTag.pink,
        calendarId: ScheduleCalendar.defaultFamilyId,
        blocksBookings: false,
      ),
    ];

    final items = <ScheduleItem>[
      ScheduleItem(
        id: 'itm-sync',
        title: '產品路線圖同步會議',
        kind: ScheduleItemKind.event,
        startTime: DateTime(today.year, today.month, today.day, 11, 30),
        endTime: DateTime(today.year, today.month, today.day, 12, 15),
        location: 'FaceTime · 設計團隊',
        notes: '對齊第一季 iOS 上架里程碑。',
        colorTag: HazelColorTag.blue,
        calendarId: ScheduleCalendar.defaultWorkId,
        reminder: ReminderLead.fifteenMin,
      ),
      ScheduleItem(
        id: 'itm-memo-1',
        title: '上架前檢查備忘',
        kind: ScheduleItemKind.memo,
        startTime: DateTime(today.year, today.month, today.day, 9, 0),
        endTime: DateTime(today.year, today.month, today.day, 9, 30),
        isAllDay: true,
        blocksBookings: false,
        notes: '確認 iOS 圖示、TestFlight 測試說明與繁體介面是否齊全。',
        colorTag: HazelColorTag.pink,
        calendarId: ScheduleCalendar.defaultWorkId,
        reminder: ReminderLead.none,
      ),
      ScheduleItem(
        id: 'itm-task-1',
        title: '寄送提案簡報給林語柔',
        kind: ScheduleItemKind.task,
        startTime: DateTime(today.year, today.month, today.day, 13, 30),
        endTime: DateTime(today.year, today.month, today.day, 14, 0),
        notes: '附上更新後的開發時程估價。',
        colorTag: HazelColorTag.orange,
        calendarId: ScheduleCalendar.defaultWorkId,
        blocksBookings: false,
      ),
      ScheduleItem(
        id: 'itm-task-2',
        title: '確認週五場地預訂時間',
        kind: ScheduleItemKind.task,
        startTime: DateTime(today.year, today.month, today.day, 16, 45),
        endTime: DateTime(today.year, today.month, today.day, 17, 15),
        colorTag: HazelColorTag.green,
        calendarId: ScheduleCalendar.defaultPersonalId,
        blocksBookings: false,
        completedDateKeys: [todayKey],
      ),
      ScheduleItem(
        id: 'itm-tomorrow-coffee',
        title: '與陳宇軒喝咖啡聊聊',
        kind: ScheduleItemKind.event,
        startTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 11, 30),
        endTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 12, 15),
        location: '大安區咖啡館',
        colorTag: HazelColorTag.hazel,
        calendarId: ScheduleCalendar.defaultPersonalId,
      ),
      ScheduleItem(
        id: 'itm-dayafter-memo',
        title: '每週重點備忘',
        kind: ScheduleItemKind.memo,
        startTime: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 14, 0),
        endTime: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 14, 30),
        isAllDay: true,
        blocksBookings: false,
        notes: '檢視預約行程並整理下週待辦重點。',
        colorTag: HazelColorTag.indigo,
        calendarId: ScheduleCalendar.defaultWorkId,
        recurrence: RecurrenceRule.weekly,
      ),
    ];

    final bookings = <Booking>[
      Booking(
        id: 'bk-1',
        title: '牙醫定期檢查',
        withWhom: '悅心牙醫診所',
        contact: '02-2771-8800',
        startTime: DateTime(today.year, today.month, today.day, 14, 0),
        endTime: DateTime(today.year, today.month, today.day, 15, 0),
        notes: '半年洗牙與檢查，提早 10 分鐘報到。',
        status: BookingStatus.confirmed,
        colorTag: HazelColorTag.green,
        calendarId: ScheduleCalendar.defaultHealthId,
      ),
      Booking(
        id: 'bk-2',
        title: '餐廳午茶訂位',
        withWhom: '小春日和餐酒館 · 2 位',
        contact: '訂位編號 #A408',
        startTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 14, 0),
        endTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 15, 0),
        notes: '已備註靠窗座位。',
        status: BookingStatus.confirmed,
        colorTag: HazelColorTag.orange,
        calendarId: ScheduleCalendar.defaultFamilyId,
      ),
      Booking(
        id: 'bk-3',
        title: '剪髮與護髮預約',
        withWhom: 'Atelier 髮廊',
        contact: '設計師 Chloe',
        startTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          15,
          0,
        ),
        endTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          15,
          45,
        ),
        notes: '修剪瀏海與深層護髮。',
        status: BookingStatus.completed,
        colorTag: HazelColorTag.pink,
        calendarId: ScheduleCalendar.defaultPersonalId,
      ),
    ];

    return HazelSnapshot(
      items: items,
      bookings: bookings,
      routines: routines,
      calendars: ScheduleCalendar.defaults(traditionalChinese: true),
      availability: const AvailabilitySettings(),
      themeMode: HazelThemeMode.system,
      defaultReminder: ReminderLead.fifteenMin,
      localeMode: HazelLocaleMode.zhHant,
    );
  }
}
