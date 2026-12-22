// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hazel';

  @override
  String get tabToday => 'Today';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabBookings => 'Bookings';

  @override
  String get tabRoutines => 'Routines';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDone => 'Done';

  @override
  String get actionSave => 'Save';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionClose => 'Close';

  @override
  String get actionOk => 'OK';

  @override
  String get actionSelect => 'Select';

  @override
  String get labelToday => 'Today';

  @override
  String get labelTomorrow => 'Tomorrow';

  @override
  String get labelAllDay => 'All Day';

  @override
  String get kindEvent => 'Event';

  @override
  String get kindMemo => 'Memo';

  @override
  String get kindRoutine => 'Routine';

  @override
  String get kindBooking => 'Booking';

  @override
  String get kindTask => 'Task';

  @override
  String get badgeProtected => 'Protected';

  @override
  String get recurrenceNone => 'Does not repeat';

  @override
  String get recurrenceDaily => 'Every day';

  @override
  String get recurrenceWeekdays => 'Weekdays (Mon–Fri)';

  @override
  String get recurrenceWeekly => 'Every week';

  @override
  String get recurrenceMonthly => 'Every month';

  @override
  String get reminderNone => 'None';

  @override
  String get reminderAtTime => 'At time of event';

  @override
  String get reminderFiveMin => '5 minutes before';

  @override
  String get reminderFifteenMin => '15 minutes before';

  @override
  String get reminderThirtyMin => '30 minutes before';

  @override
  String get reminderOneHour => '1 hour before';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get sectionTimeline => 'TIMELINE';

  @override
  String get sectionMemos => 'MEMOS';

  @override
  String get addMemoButton => '+ Add Memo';

  @override
  String todayNoMemos(String date) {
    return 'No memos for $date. Tap “+ Add Memo” to jot something down.';
  }

  @override
  String get sectionTasksAndReminders => 'TASKS & REMINDERS';

  @override
  String get addTaskButton => '+ Add Task';

  @override
  String get todayClearTitle => 'Clear Schedule';

  @override
  String get todayClearSubtitle =>
      'No events, routines, or bookings scheduled for this day.';

  @override
  String get todayAddToTimeline => 'Add to Timeline';

  @override
  String todayNoTasks(String date) {
    return 'No tasks due on $date. Tap “+ Add Task” to capture one.';
  }

  @override
  String get statEvents => 'Events';

  @override
  String get statMemo => 'Memos';

  @override
  String get statBookings => 'Bookings';

  @override
  String get statTasks => 'Tasks';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarAgenda => 'Upcoming Agenda';

  @override
  String get filterAll => 'All';

  @override
  String get filterEvents => 'Events';

  @override
  String get filterBookings => 'Bookings';

  @override
  String get filterMemos => 'Memos';

  @override
  String get filterTasks => 'Tasks';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmptyTitle => 'Nothing Scheduled';

  @override
  String get calendarEmptySubtitle =>
      'Tap the button below to schedule an event, memo, or booking on this day.';

  @override
  String get calendarScheduleAction => 'Schedule Something';

  @override
  String agendaEmptyTitle(String filter) {
    return 'No Upcoming $filter';
  }

  @override
  String get agendaEmptySubtitle =>
      'Nothing matches this filter across the next 14 days.';

  @override
  String get bookingsAppointments => 'Bookings';

  @override
  String get bookingsBookSlot => 'Book Slot';

  @override
  String get bookingsAvailability => 'Availability';

  @override
  String bookingsUpcomingHeader(int count) {
    return 'UPCOMING ($count)';
  }

  @override
  String bookingsPastHeader(int count) {
    return 'PAST & ARCHIVED ($count)';
  }

  @override
  String get bookingsBookSlotShort => '+ New Booking';

  @override
  String get bookingsEmptyTitle => 'No Bookings Yet';

  @override
  String get bookingsEmptySubtitle =>
      'Enter any appointment, reservation, or meeting and pick a conflict-free time slot.';

  @override
  String get bookingsEmptyAction => 'Book a Slot';

  @override
  String get bookingsNoUpcoming =>
      'No upcoming bookings. Switch to “Book Slot” to add one.';

  @override
  String get bookingsStepDetails => '1. BOOKING & DURATION';

  @override
  String get bookingsStepChooseDate => '2. CHOOSE DATE';

  @override
  String bookingsStepSlots(String date) {
    return '3. AVAILABLE SLOTS ($date)';
  }

  @override
  String get bookingsStepOptionalDetails => '4. EXTRA DETAILS (OPTIONAL)';

  @override
  String bookingsSlotsOpen(int count) {
    return '$count open';
  }

  @override
  String get bookingsSlotsFull => 'Full';

  @override
  String bookingsNoSlotsOnDate(String date) {
    return 'No open slots on $date. Pick another date or adjust your availability hours & protected blocks.';
  }

  @override
  String get placeholderBookingTitle =>
      'Booking title (e.g. Dentist, Dinner, Haircut)';

  @override
  String get placeholderBookingWith => 'Place or person (optional)';

  @override
  String get placeholderBookingContact =>
      'Phone, email, or confirmation # (optional)';

  @override
  String get placeholderBookingAgenda => 'Notes or reminders (optional)';

  @override
  String get confirmBookingButton => 'Confirm Booking';

  @override
  String bookAtDateTimeButton(String dateTime) {
    return 'Book $dateTime';
  }

  @override
  String get dialogMissingDetails => 'Missing Details';

  @override
  String get dialogSelectSlotFirst => 'Select an available time slot first.';

  @override
  String get dialogEnterBookingTitle =>
      'Enter what you are booking to confirm.';

  @override
  String get dialogBookingConfirmed => 'Booking Confirmed';

  @override
  String dialogBookingConfirmedBody(String title, String dateTime) {
    return '“$title” is scheduled for $dateTime.';
  }

  @override
  String get actionMarkConfirmed => 'Mark Confirmed';

  @override
  String get actionMarkCompleted => 'Mark Completed';

  @override
  String get actionCancelAppointment => 'Cancel Booking';

  @override
  String get actionDeleteBooking => 'Delete Booking';

  @override
  String get availabilityWorkingDays => 'BOOKABLE DAYS';

  @override
  String get availabilityWorkingDaysFooter =>
      'Protected routines and personal events automatically hide conflicting slots inside these hours.';

  @override
  String get availabilityStartTime => 'Start Time';

  @override
  String get availabilityEndTime => 'End Time';

  @override
  String get availabilityStartOfDay => 'Start of Day';

  @override
  String get availabilityEndOfDay => 'End of Day';

  @override
  String get availabilityBuffer => 'Buffer Between Bookings';

  @override
  String get availabilitySlotInterval => 'Slot Interval';

  @override
  String get availabilityNoBuffer => 'No buffer';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String minutesLong(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get routinesWeeklyBlocks => 'Weekly Hours';

  @override
  String get routinesActive => 'Active Routines';

  @override
  String get routinesShielded => 'Shielded';

  @override
  String get routinesSectionHeader => 'RECURRING TIME BLOCKS';

  @override
  String get routinesEmptyTitle => 'Protect Your Best Hours';

  @override
  String get routinesEmptySubtitle =>
      'Create recurring Deep Work blocks and daily routines that appear on Today and shield your availability.';

  @override
  String get routinesCreateButton => 'Create Time Block';

  @override
  String get routinesShieldsBookings => 'Shields bookings';

  @override
  String get routinesCheckOff => 'Check Off';

  @override
  String get routinesDone => 'Done';

  @override
  String get routineNewTitle => 'New Time Block';

  @override
  String get routineEditTitle => 'Edit Routine';

  @override
  String get routineDetailsHeader => 'ROUTINE DETAILS';

  @override
  String get placeholderRoutineTitle => 'Title (e.g. Deep Work, Morning Walk)';

  @override
  String get routineScheduleHeader => 'SCHEDULE & DURATION';

  @override
  String get routineStartsAt => 'Starts at';

  @override
  String get routineProtectionHeader => 'BOOKING PROTECTION & COLOR';

  @override
  String get routineProtectTitle => 'Protect from overlapping bookings';

  @override
  String get routineProtectSubtitle =>
      'Prevents open slots from overlapping this block';

  @override
  String get routineNotesHeader => 'NOTES';

  @override
  String get placeholderRoutineNotes => 'Ritual checklist or intention...';

  @override
  String get routineDeleteButton => 'Delete Routine';

  @override
  String get categoryMemo => 'Memo';

  @override
  String get categoryRoutine => 'Routine';

  @override
  String get categoryWellness => 'Wellness';

  @override
  String get categoryAdmin => 'Admin';

  @override
  String get entryNewTitle => 'New Schedule';

  @override
  String entryEditTitle(String kind) {
    return 'Edit $kind';
  }

  @override
  String get placeholderEventTitle => 'Event title';

  @override
  String get placeholderMemoTitle => 'Memo title';

  @override
  String get placeholderMemoBody => 'Write your memo, notes, or ideas...';

  @override
  String get entryPinToTime => 'Pin to a specific time';

  @override
  String get placeholderTaskTitle => 'Task title';

  @override
  String get placeholderLocation => 'Location or video link';

  @override
  String get entryScheduleHeader => 'SCHEDULE';

  @override
  String get entryAllDay => 'All-day';

  @override
  String get entryStarts => 'Starts';

  @override
  String get entryEnds => 'Ends';

  @override
  String get entryRepeat => 'Repeat';

  @override
  String get entryAlert => 'Alert';

  @override
  String get entryReminderAlert => 'Reminder Alert';

  @override
  String get entryProtectionHeader => 'PROTECTION & STYLE';

  @override
  String get entryBlockBookings => 'Block overlapping bookings';

  @override
  String get entryBlockBookingsSubtitle =>
      'Hides this window from open booking slots';

  @override
  String get entryNotesPlaceholder =>
      'Add details, checklist, or meeting agenda...';

  @override
  String get entryBookingDetailsHeader => 'BOOKING DETAILS';

  @override
  String get entryBookingTimeHeader => 'BOOKING TIME';

  @override
  String get entryBookingColorHeader => 'ACCENT COLOR';

  @override
  String get errorEnterTitle => 'Please enter a title.';

  @override
  String conflictOverlapWarning(String title, String timeRange) {
    return 'Overlaps with “$title” ($timeRange)';
  }

  @override
  String get detailProtectedLabel =>
      'Protected — blocks overlapping booking slots';

  @override
  String get detailMarkNotDone => 'Mark as Not Done';

  @override
  String get detailComplete => 'Complete';

  @override
  String get detailCancelSlot => 'Cancel Slot';

  @override
  String detailDeleteTitle(String kind) {
    return 'Delete $kind?';
  }

  @override
  String detailDeleteMessage(String title) {
    return '“$title” will be removed from your local schedule.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceHeader => 'APPEARANCE';

  @override
  String get settingsLanguageHeader => 'LANGUAGE';

  @override
  String get settingsDefaultsHeader => 'SCHEDULING DEFAULTS';

  @override
  String get settingsDefaultAlert => 'Default Alert';

  @override
  String get settingsDefaultAlertTitle => 'Default Alert Reminder';

  @override
  String get settingsBookingHours => 'Booking Hours';

  @override
  String settingsDaysPerWeek(int days) {
    return '${days}d/wk';
  }

  @override
  String settingsHoursBuffer(String hours, int buffer) {
    return '$hours · ${buffer}m buffer';
  }

  @override
  String get settingsStorageHeader => 'LOCAL STORAGE';

  @override
  String get settingsStorageFooter =>
      'All events, bookings, and routines are stored locally on your device for instant offline access.';

  @override
  String get settingsOfflineMode => 'Offline-First Mode';

  @override
  String get settingsReloadSample => 'Reload Sample Schedule';

  @override
  String get settingsClearAll => 'Clear All Schedule Data';

  @override
  String get dialogLoadSampleTitle => 'Load Sample Schedule?';

  @override
  String get dialogLoadSampleBody =>
      'This replaces your current local events, bookings, and routines with Hazel’s demo dataset.';

  @override
  String get dialogLoadSampleAction => 'Load Sample';

  @override
  String get dialogClearAllTitle => 'Clear All Schedule Data?';

  @override
  String get dialogClearAllBody =>
      'Removes all local events, tasks, bookings, and routines. Your availability hours will be kept.';

  @override
  String get dialogClearAllAction => 'Clear All';

  @override
  String get subtitleBooking => 'Booking';

  @override
  String get subtitleRecurringRoutine => 'Recurring routine';

  @override
  String get clearDayButton => 'Clear Day';

  @override
  String get clearWeekButton => 'Clear Week';

  @override
  String get restoreButton => 'Restore';

  @override
  String clearedDayBanner(String date) {
    return 'Cleared $date';
  }

  @override
  String clearedWeekBanner(String date) {
    return 'Cleared week of $date';
  }

  @override
  String get clearedAllBanner => 'Cleared all schedule data';

  @override
  String get settingsRestoreCleared => 'Restore Last Cleared Schedule';

  @override
  String get routineFrequencyWeekly => 'Weekly';

  @override
  String get routineFrequencyMonthly => 'Monthly';

  @override
  String get routineMonthlyPrefix => 'Monthly';

  @override
  String routineMonthlySelected(String days) {
    return 'Selected days: $days';
  }

  @override
  String get todayTimedTasksNote =>
      'Timed tasks appear in the timeline above. Tap “+ Add Task” to add an untimed task.';

  @override
  String get calendarsTitle => 'Calendars';

  @override
  String get calendarsManageButton => 'Manage';

  @override
  String get calendarsShowAll => 'Show All';

  @override
  String get calendarsShowOnly => 'Only';

  @override
  String calendarsVisibleSummary(int visible, int total) {
    return '$visible of $total shown';
  }

  @override
  String get calendarsListHeader => 'MY CALENDARS';

  @override
  String get calendarsListFooter =>
      'Toggle any calendars on or off to choose which ones appear on Today and Calendar. Long-press a calendar chip to show only that one.';

  @override
  String get calendarsNewTitle => 'New Calendar';

  @override
  String get calendarsEditTitle => 'Edit Calendar';

  @override
  String get calendarsAddButton => '+ Add Calendar';

  @override
  String get calendarsNamePlaceholder =>
      'Calendar name (e.g. Study, Side Project)';

  @override
  String get calendarsDeleteButton => 'Delete Calendar';

  @override
  String get calendarsDeleteConfirmTitle => 'Delete Calendar?';

  @override
  String calendarsDeleteConfirmBody(String name) {
    return 'Items in “$name” will be moved to another calendar so nothing is lost.';
  }

  @override
  String get entryCalendarLabel => 'Calendar';

  @override
  String get settingsCalendarsTitle => 'Calendars';
}
