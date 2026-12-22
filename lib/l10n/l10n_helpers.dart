import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

import '../models/booking.dart';
import '../models/schedule_item.dart';
import '../services/schedule_engine.dart';
import '../theme/hazel_theme.dart';
import 'app_localizations.dart';

/// User-selectable language override.
enum HazelLocaleMode {
  system,
  en,
  zhHant;

  Locale? get locale => switch (this) {
    HazelLocaleMode.system => null,
    HazelLocaleMode.en => const Locale('en'),
    HazelLocaleMode.zhHant => const Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hant',
    ),
  };

  static HazelLocaleMode fromName(String? value) {
    return HazelLocaleMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => HazelLocaleMode.system,
    );
  }
}

extension HazelL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  bool get isZh => Localizations.localeOf(this).languageCode == 'zh';

  String get intlLocale => isZh ? 'zh_Hant' : 'en_US';
}

extension HazelEnumL10n on AppLocalizations {
  String themeLabel(HazelThemeMode mode) => switch (mode) {
    HazelThemeMode.system => themeSystem,
    HazelThemeMode.light => themeLight,
    HazelThemeMode.dark => themeDark,
  };

  String localeLabel(HazelLocaleMode mode) => switch (mode) {
    HazelLocaleMode.system => languageSystem,
    HazelLocaleMode.en => languageEnglish,
    HazelLocaleMode.zhHant => languageTraditionalChinese,
  };

  String itemKindLabel(ScheduleItemKind kind) => switch (kind) {
    ScheduleItemKind.event => kindEvent,
    ScheduleItemKind.memo => kindMemo,
    ScheduleItemKind.task => kindTask,
  };

  String timelineSourceLabel(TimelineEntrySource source) => switch (source) {
    TimelineEntrySource.event => kindEvent,
    TimelineEntrySource.memo => kindMemo,
    TimelineEntrySource.routine => kindRoutine,
    TimelineEntrySource.booking => kindBooking,
    TimelineEntrySource.task => kindTask,
  };

  String recurrenceLabel(RecurrenceRule rule) => switch (rule) {
    RecurrenceRule.none => recurrenceNone,
    RecurrenceRule.daily => recurrenceDaily,
    RecurrenceRule.weekdays => recurrenceWeekdays,
    RecurrenceRule.weekly => recurrenceWeekly,
    RecurrenceRule.monthly => recurrenceMonthly,
  };

  String reminderLabel(ReminderLead lead) => switch (lead) {
    ReminderLead.none => reminderNone,
    ReminderLead.atTime => reminderAtTime,
    ReminderLead.fiveMin => reminderFiveMin,
    ReminderLead.fifteenMin => reminderFifteenMin,
    ReminderLead.thirtyMin => reminderThirtyMin,
    ReminderLead.oneHour => reminderOneHour,
  };

  String bookingStatusLabel(BookingStatus status) => switch (status) {
    BookingStatus.confirmed => statusConfirmed,
    BookingStatus.pending => statusPending,
    BookingStatus.completed => statusCompleted,
    BookingStatus.cancelled => statusCancelled,
  };

  String routineCategoryLabel(String category) => switch (category) {
    'Memo' || 'Focus' => categoryMemo,
    'Routine' => categoryRoutine,
    'Wellness' => categoryWellness,
    'Admin' => categoryAdmin,
    _ => category,
  };
}

/// Locale-aware date, weekday, time, and duration formatters for English and
/// Traditional Chinese.
class HazelDateFormat {
  static const List<String> _enInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _zhInitials = ['一', '二', '三', '四', '五', '六', '日'];
  static const List<String> _enShortDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _zhShortDays = [
    '週一',
    '週二',
    '週三',
    '週四',
    '週五',
    '週六',
    '週日',
  ];

  static final DateFormat _enMonthYear = DateFormat('MMMM yyyy', 'en_US');
  static final DateFormat _enNavDayTitle = DateFormat('EEE, MMM d', 'en_US');
  static final DateFormat _enFullDayHeading = DateFormat(
    'EEEE, MMM d',
    'en_US',
  );
  static final DateFormat _enFullDateWithYear = DateFormat(
    'EEEE, MMM d, yyyy',
    'en_US',
  );
  static final DateFormat _enShortMonthDay = DateFormat('MMM d', 'en_US');
  static final DateFormat _enShortDateWithYear = DateFormat(
    'MMM d, yyyy',
    'en_US',
  );
  static final DateFormat _enShortDateTime = DateFormat(
    'MMM d, h:mm a',
    'en_US',
  );
  static final DateFormat _enBookingDateTime = DateFormat(
    'EEE, MMM d · h:mm a',
    'en_US',
  );

  static List<String> weekdayInitials(BuildContext context) =>
      context.isZh ? _zhInitials : _enInitials;

  static String weekdayInitial(BuildContext context, int isoWeekday) =>
      weekdayInitials(context)[(isoWeekday - 1).clamp(0, 6)];

  static String weekdayShort(BuildContext context, int isoWeekday) =>
      (context.isZh ? _zhShortDays : _enShortDays)[(isoWeekday - 1).clamp(
        0,
        6,
      )];

  static String monthYear(BuildContext context, DateTime date) => context.isZh
      ? '${date.year}年${date.month}月'
      : _enMonthYear.format(date);

  static String navDayTitle(BuildContext context, DateTime date) => context.isZh
      ? '${date.month}月${date.day}日 ${weekdayShort(context, date.weekday)}'
      : _enNavDayTitle.format(date);

  static String fullDayHeading(BuildContext context, DateTime date) =>
      context.isZh
      ? '${date.month}月${date.day}日 ${weekdayShort(context, date.weekday)}'
      : _enFullDayHeading.format(date);

  static String fullDateWithYear(BuildContext context, DateTime date) =>
      context.isZh
      ? '${date.year}年${date.month}月${date.day}日 ${weekdayShort(context, date.weekday)}'
      : _enFullDateWithYear.format(date);

  static String shortMonthDay(BuildContext context, DateTime date) =>
      context.isZh
      ? '${date.month}月${date.day}日'
      : _enShortMonthDay.format(date);

  static String shortDateWithYear(BuildContext context, DateTime date) =>
      context.isZh
      ? '${date.year}年${date.month}月${date.day}日'
      : _enShortDateWithYear.format(date);

  static String time(BuildContext context, DateTime date) {
    final h24 = date.hour;
    final m = date.minute.toString().padLeft(2, '0');
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    if (context.isZh) {
      final period = h24 >= 12 ? '下午' : '上午';
      return '$period $h12:$m';
    }
    final period = h24 >= 12 ? 'PM' : 'AM';
    return '$h12:$m $period';
  }

  static String minutesOfDay(BuildContext context, int minutes) {
    final normalized = minutes.clamp(0, 24 * 60 - 1);
    final dt = DateTime(2026, 1, 1, normalized ~/ 60, normalized % 60);
    return time(context, dt);
  }

  static String shortDateTime(BuildContext context, DateTime date) =>
      context.isZh
      ? '${date.month}月${date.day}日 ${time(context, date)}'
      : _enShortDateTime.format(date);

  static String bookingDateTime(BuildContext context, DateTime date) =>
      context.isZh
      ? '${date.month}月${date.day}日 ${weekdayShort(context, date.weekday)} · ${time(context, date)}'
      : _enBookingDateTime.format(date);

  static String duration(BuildContext context, int minutes) {
    if (!context.isZh) return ScheduleEngine.formatDuration(minutes);
    if (minutes < 60) return '$minutes 分鐘';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    return rem == 0 ? '$hours 小時' : '$hours 小時 $rem 分';
  }

  static String durationCompact(BuildContext context, int minutes) {
    if (!context.isZh) return ScheduleEngine.formatDuration(minutes);
    if (minutes < 60) return '$minutes分';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    return rem == 0 ? '$hours小時' : '${hours}h${rem}m';
  }
}
