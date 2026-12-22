import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalCupertinoLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalCupertinoLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hazel'**
  String get appTitle;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tabCalendar;

  /// No description provided for @tabBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get tabBookings;

  /// No description provided for @tabRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get tabRoutines;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get actionSelect;

  /// No description provided for @labelToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get labelToday;

  /// No description provided for @labelTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get labelTomorrow;

  /// No description provided for @labelAllDay.
  ///
  /// In en, this message translates to:
  /// **'All Day'**
  String get labelAllDay;

  /// No description provided for @kindEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get kindEvent;

  /// No description provided for @kindMemo.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get kindMemo;

  /// No description provided for @kindRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get kindRoutine;

  /// No description provided for @kindBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get kindBooking;

  /// No description provided for @kindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get kindTask;

  /// No description provided for @badgeProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get badgeProtected;

  /// No description provided for @recurrenceNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get recurrenceNone;

  /// No description provided for @recurrenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get recurrenceDaily;

  /// No description provided for @recurrenceWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays (Mon–Fri)'**
  String get recurrenceWeekdays;

  /// No description provided for @recurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get recurrenceWeekly;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get recurrenceMonthly;

  /// No description provided for @reminderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reminderNone;

  /// No description provided for @reminderAtTime.
  ///
  /// In en, this message translates to:
  /// **'At time of event'**
  String get reminderAtTime;

  /// No description provided for @reminderFiveMin.
  ///
  /// In en, this message translates to:
  /// **'5 minutes before'**
  String get reminderFiveMin;

  /// No description provided for @reminderFifteenMin.
  ///
  /// In en, this message translates to:
  /// **'15 minutes before'**
  String get reminderFifteenMin;

  /// No description provided for @reminderThirtyMin.
  ///
  /// In en, this message translates to:
  /// **'30 minutes before'**
  String get reminderThirtyMin;

  /// No description provided for @reminderOneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get reminderOneHour;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTraditionalChinese.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get languageTraditionalChinese;

  /// No description provided for @sectionTimeline.
  ///
  /// In en, this message translates to:
  /// **'TIMELINE'**
  String get sectionTimeline;

  /// No description provided for @sectionMemos.
  ///
  /// In en, this message translates to:
  /// **'MEMOS'**
  String get sectionMemos;

  /// No description provided for @addMemoButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Memo'**
  String get addMemoButton;

  /// No description provided for @todayNoMemos.
  ///
  /// In en, this message translates to:
  /// **'No memos for {date}. Tap “+ Add Memo” to jot something down.'**
  String todayNoMemos(String date);

  /// No description provided for @sectionTasksAndReminders.
  ///
  /// In en, this message translates to:
  /// **'TASKS & REMINDERS'**
  String get sectionTasksAndReminders;

  /// No description provided for @addTaskButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Task'**
  String get addTaskButton;

  /// No description provided for @todayClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Schedule'**
  String get todayClearTitle;

  /// No description provided for @todayClearSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No events, routines, or bookings scheduled for this day.'**
  String get todayClearSubtitle;

  /// No description provided for @todayAddToTimeline.
  ///
  /// In en, this message translates to:
  /// **'Add to Timeline'**
  String get todayAddToTimeline;

  /// No description provided for @todayNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks due on {date}. Tap “+ Add Task” to capture one.'**
  String todayNoTasks(String date);

  /// No description provided for @statEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get statEvents;

  /// No description provided for @statMemo.
  ///
  /// In en, this message translates to:
  /// **'Memos'**
  String get statMemo;

  /// No description provided for @statBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get statBookings;

  /// No description provided for @statTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get statTasks;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarAgenda.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Agenda'**
  String get calendarAgenda;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get filterEvents;

  /// No description provided for @filterBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get filterBookings;

  /// No description provided for @filterMemos.
  ///
  /// In en, this message translates to:
  /// **'Memos'**
  String get filterMemos;

  /// No description provided for @filterTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get filterTasks;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @calendarEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing Scheduled'**
  String get calendarEmptyTitle;

  /// No description provided for @calendarEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to schedule an event, memo, or booking on this day.'**
  String get calendarEmptySubtitle;

  /// No description provided for @calendarScheduleAction.
  ///
  /// In en, this message translates to:
  /// **'Schedule Something'**
  String get calendarScheduleAction;

  /// No description provided for @agendaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Upcoming {filter}'**
  String agendaEmptyTitle(String filter);

  /// No description provided for @agendaEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this filter across the next 14 days.'**
  String get agendaEmptySubtitle;

  /// No description provided for @bookingsAppointments.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookingsAppointments;

  /// No description provided for @bookingsBookSlot.
  ///
  /// In en, this message translates to:
  /// **'Book Slot'**
  String get bookingsBookSlot;

  /// No description provided for @bookingsAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get bookingsAvailability;

  /// No description provided for @bookingsUpcomingHeader.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING ({count})'**
  String bookingsUpcomingHeader(int count);

  /// No description provided for @bookingsPastHeader.
  ///
  /// In en, this message translates to:
  /// **'PAST & ARCHIVED ({count})'**
  String bookingsPastHeader(int count);

  /// No description provided for @bookingsBookSlotShort.
  ///
  /// In en, this message translates to:
  /// **'+ New Booking'**
  String get bookingsBookSlotShort;

  /// No description provided for @bookingsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Bookings Yet'**
  String get bookingsEmptyTitle;

  /// No description provided for @bookingsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter any appointment, reservation, or meeting and pick a conflict-free time slot.'**
  String get bookingsEmptySubtitle;

  /// No description provided for @bookingsEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Book a Slot'**
  String get bookingsEmptyAction;

  /// No description provided for @bookingsNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings. Switch to “Book Slot” to add one.'**
  String get bookingsNoUpcoming;

  /// No description provided for @bookingsStepDetails.
  ///
  /// In en, this message translates to:
  /// **'1. BOOKING & DURATION'**
  String get bookingsStepDetails;

  /// No description provided for @bookingsStepChooseDate.
  ///
  /// In en, this message translates to:
  /// **'2. CHOOSE DATE'**
  String get bookingsStepChooseDate;

  /// No description provided for @bookingsStepSlots.
  ///
  /// In en, this message translates to:
  /// **'3. AVAILABLE SLOTS ({date})'**
  String bookingsStepSlots(String date);

  /// No description provided for @bookingsStepOptionalDetails.
  ///
  /// In en, this message translates to:
  /// **'4. EXTRA DETAILS (OPTIONAL)'**
  String get bookingsStepOptionalDetails;

  /// No description provided for @bookingsSlotsOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String bookingsSlotsOpen(int count);

  /// No description provided for @bookingsSlotsFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get bookingsSlotsFull;

  /// No description provided for @bookingsNoSlotsOnDate.
  ///
  /// In en, this message translates to:
  /// **'No open slots on {date}. Pick another date or adjust your availability hours & protected blocks.'**
  String bookingsNoSlotsOnDate(String date);

  /// No description provided for @placeholderBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking title (e.g. Dentist, Dinner, Haircut)'**
  String get placeholderBookingTitle;

  /// No description provided for @placeholderBookingWith.
  ///
  /// In en, this message translates to:
  /// **'Place or person (optional)'**
  String get placeholderBookingWith;

  /// No description provided for @placeholderBookingContact.
  ///
  /// In en, this message translates to:
  /// **'Phone, email, or confirmation # (optional)'**
  String get placeholderBookingContact;

  /// No description provided for @placeholderBookingAgenda.
  ///
  /// In en, this message translates to:
  /// **'Notes or reminders (optional)'**
  String get placeholderBookingAgenda;

  /// No description provided for @confirmBookingButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBookingButton;

  /// No description provided for @bookAtDateTimeButton.
  ///
  /// In en, this message translates to:
  /// **'Book {dateTime}'**
  String bookAtDateTimeButton(String dateTime);

  /// No description provided for @dialogMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Missing Details'**
  String get dialogMissingDetails;

  /// No description provided for @dialogSelectSlotFirst.
  ///
  /// In en, this message translates to:
  /// **'Select an available time slot first.'**
  String get dialogSelectSlotFirst;

  /// No description provided for @dialogEnterBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter what you are booking to confirm.'**
  String get dialogEnterBookingTitle;

  /// No description provided for @dialogBookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmed'**
  String get dialogBookingConfirmed;

  /// No description provided for @dialogBookingConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is scheduled for {dateTime}.'**
  String dialogBookingConfirmedBody(String title, String dateTime);

  /// No description provided for @actionMarkConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Mark Confirmed'**
  String get actionMarkConfirmed;

  /// No description provided for @actionMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get actionMarkCompleted;

  /// No description provided for @actionCancelAppointment.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get actionCancelAppointment;

  /// No description provided for @actionDeleteBooking.
  ///
  /// In en, this message translates to:
  /// **'Delete Booking'**
  String get actionDeleteBooking;

  /// No description provided for @availabilityWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'BOOKABLE DAYS'**
  String get availabilityWorkingDays;

  /// No description provided for @availabilityWorkingDaysFooter.
  ///
  /// In en, this message translates to:
  /// **'Protected routines and personal events automatically hide conflicting slots inside these hours.'**
  String get availabilityWorkingDaysFooter;

  /// No description provided for @availabilityStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get availabilityStartTime;

  /// No description provided for @availabilityEndTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get availabilityEndTime;

  /// No description provided for @availabilityStartOfDay.
  ///
  /// In en, this message translates to:
  /// **'Start of Day'**
  String get availabilityStartOfDay;

  /// No description provided for @availabilityEndOfDay.
  ///
  /// In en, this message translates to:
  /// **'End of Day'**
  String get availabilityEndOfDay;

  /// No description provided for @availabilityBuffer.
  ///
  /// In en, this message translates to:
  /// **'Buffer Between Bookings'**
  String get availabilityBuffer;

  /// No description provided for @availabilitySlotInterval.
  ///
  /// In en, this message translates to:
  /// **'Slot Interval'**
  String get availabilitySlotInterval;

  /// No description provided for @availabilityNoBuffer.
  ///
  /// In en, this message translates to:
  /// **'No buffer'**
  String get availabilityNoBuffer;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @minutesLong.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String minutesLong(int minutes);

  /// No description provided for @routinesWeeklyBlocks.
  ///
  /// In en, this message translates to:
  /// **'Weekly Hours'**
  String get routinesWeeklyBlocks;

  /// No description provided for @routinesActive.
  ///
  /// In en, this message translates to:
  /// **'Active Routines'**
  String get routinesActive;

  /// No description provided for @routinesShielded.
  ///
  /// In en, this message translates to:
  /// **'Shielded'**
  String get routinesShielded;

  /// No description provided for @routinesSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'RECURRING TIME BLOCKS'**
  String get routinesSectionHeader;

  /// No description provided for @routinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect Your Best Hours'**
  String get routinesEmptyTitle;

  /// No description provided for @routinesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create recurring Deep Work blocks and daily routines that appear on Today and shield your availability.'**
  String get routinesEmptySubtitle;

  /// No description provided for @routinesCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create Time Block'**
  String get routinesCreateButton;

  /// No description provided for @routinesShieldsBookings.
  ///
  /// In en, this message translates to:
  /// **'Shields bookings'**
  String get routinesShieldsBookings;

  /// No description provided for @routinesCheckOff.
  ///
  /// In en, this message translates to:
  /// **'Check Off'**
  String get routinesCheckOff;

  /// No description provided for @routinesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get routinesDone;

  /// No description provided for @routineNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Time Block'**
  String get routineNewTitle;

  /// No description provided for @routineEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Routine'**
  String get routineEditTitle;

  /// No description provided for @routineDetailsHeader.
  ///
  /// In en, this message translates to:
  /// **'ROUTINE DETAILS'**
  String get routineDetailsHeader;

  /// No description provided for @placeholderRoutineTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (e.g. Deep Work, Morning Walk)'**
  String get placeholderRoutineTitle;

  /// No description provided for @routineScheduleHeader.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULE & DURATION'**
  String get routineScheduleHeader;

  /// No description provided for @routineStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get routineStartsAt;

  /// No description provided for @routineProtectionHeader.
  ///
  /// In en, this message translates to:
  /// **'BOOKING PROTECTION & COLOR'**
  String get routineProtectionHeader;

  /// No description provided for @routineProtectTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect from overlapping bookings'**
  String get routineProtectTitle;

  /// No description provided for @routineProtectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prevents open slots from overlapping this block'**
  String get routineProtectSubtitle;

  /// No description provided for @routineNotesHeader.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get routineNotesHeader;

  /// No description provided for @placeholderRoutineNotes.
  ///
  /// In en, this message translates to:
  /// **'Ritual checklist or intention...'**
  String get placeholderRoutineNotes;

  /// No description provided for @routineDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Routine'**
  String get routineDeleteButton;

  /// No description provided for @categoryMemo.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get categoryMemo;

  /// No description provided for @categoryRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get categoryRoutine;

  /// No description provided for @categoryWellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get categoryWellness;

  /// No description provided for @categoryAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get categoryAdmin;

  /// No description provided for @entryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Schedule'**
  String get entryNewTitle;

  /// No description provided for @entryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {kind}'**
  String entryEditTitle(String kind);

  /// No description provided for @placeholderEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get placeholderEventTitle;

  /// No description provided for @placeholderMemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Memo title'**
  String get placeholderMemoTitle;

  /// No description provided for @placeholderMemoBody.
  ///
  /// In en, this message translates to:
  /// **'Write your memo, notes, or ideas...'**
  String get placeholderMemoBody;

  /// No description provided for @entryPinToTime.
  ///
  /// In en, this message translates to:
  /// **'Pin to a specific time'**
  String get entryPinToTime;

  /// No description provided for @placeholderTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get placeholderTaskTitle;

  /// No description provided for @placeholderLocation.
  ///
  /// In en, this message translates to:
  /// **'Location or video link'**
  String get placeholderLocation;

  /// No description provided for @entryScheduleHeader.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULE'**
  String get entryScheduleHeader;

  /// No description provided for @entryAllDay.
  ///
  /// In en, this message translates to:
  /// **'All-day'**
  String get entryAllDay;

  /// No description provided for @entryStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get entryStarts;

  /// No description provided for @entryEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get entryEnds;

  /// No description provided for @entryRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get entryRepeat;

  /// No description provided for @entryAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get entryAlert;

  /// No description provided for @entryReminderAlert.
  ///
  /// In en, this message translates to:
  /// **'Reminder Alert'**
  String get entryReminderAlert;

  /// No description provided for @entryProtectionHeader.
  ///
  /// In en, this message translates to:
  /// **'PROTECTION & STYLE'**
  String get entryProtectionHeader;

  /// No description provided for @entryBlockBookings.
  ///
  /// In en, this message translates to:
  /// **'Block overlapping bookings'**
  String get entryBlockBookings;

  /// No description provided for @entryBlockBookingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hides this window from open booking slots'**
  String get entryBlockBookingsSubtitle;

  /// No description provided for @entryNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add details, checklist, or meeting agenda...'**
  String get entryNotesPlaceholder;

  /// No description provided for @entryBookingDetailsHeader.
  ///
  /// In en, this message translates to:
  /// **'BOOKING DETAILS'**
  String get entryBookingDetailsHeader;

  /// No description provided for @entryBookingTimeHeader.
  ///
  /// In en, this message translates to:
  /// **'BOOKING TIME'**
  String get entryBookingTimeHeader;

  /// No description provided for @entryBookingColorHeader.
  ///
  /// In en, this message translates to:
  /// **'ACCENT COLOR'**
  String get entryBookingColorHeader;

  /// No description provided for @errorEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title.'**
  String get errorEnterTitle;

  /// No description provided for @conflictOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'Overlaps with “{title}” ({timeRange})'**
  String conflictOverlapWarning(String title, String timeRange);

  /// No description provided for @detailProtectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Protected — blocks overlapping booking slots'**
  String get detailProtectedLabel;

  /// No description provided for @detailMarkNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as Not Done'**
  String get detailMarkNotDone;

  /// No description provided for @detailComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get detailComplete;

  /// No description provided for @detailCancelSlot.
  ///
  /// In en, this message translates to:
  /// **'Cancel Slot'**
  String get detailCancelSlot;

  /// No description provided for @detailDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {kind}?'**
  String detailDeleteTitle(String kind);

  /// No description provided for @detailDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be removed from your local schedule.'**
  String detailDeleteMessage(String title);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearanceHeader.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get settingsAppearanceHeader;

  /// No description provided for @settingsLanguageHeader.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get settingsLanguageHeader;

  /// No description provided for @settingsDefaultsHeader.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULING DEFAULTS'**
  String get settingsDefaultsHeader;

  /// No description provided for @settingsDefaultAlert.
  ///
  /// In en, this message translates to:
  /// **'Default Alert'**
  String get settingsDefaultAlert;

  /// No description provided for @settingsDefaultAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Alert Reminder'**
  String get settingsDefaultAlertTitle;

  /// No description provided for @settingsBookingHours.
  ///
  /// In en, this message translates to:
  /// **'Booking Hours'**
  String get settingsBookingHours;

  /// No description provided for @settingsDaysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{days}d/wk'**
  String settingsDaysPerWeek(int days);

  /// No description provided for @settingsHoursBuffer.
  ///
  /// In en, this message translates to:
  /// **'{hours} · {buffer}m buffer'**
  String settingsHoursBuffer(String hours, int buffer);

  /// No description provided for @settingsStorageHeader.
  ///
  /// In en, this message translates to:
  /// **'LOCAL STORAGE'**
  String get settingsStorageHeader;

  /// No description provided for @settingsStorageFooter.
  ///
  /// In en, this message translates to:
  /// **'All events, bookings, and routines are stored locally on your device for instant offline access.'**
  String get settingsStorageFooter;

  /// No description provided for @settingsOfflineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline-First Mode'**
  String get settingsOfflineMode;

  /// No description provided for @settingsReloadSample.
  ///
  /// In en, this message translates to:
  /// **'Reload Sample Schedule'**
  String get settingsReloadSample;

  /// No description provided for @settingsClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All Schedule Data'**
  String get settingsClearAll;

  /// No description provided for @dialogLoadSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Load Sample Schedule?'**
  String get dialogLoadSampleTitle;

  /// No description provided for @dialogLoadSampleBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces your current local events, bookings, and routines with Hazel’s demo dataset.'**
  String get dialogLoadSampleBody;

  /// No description provided for @dialogLoadSampleAction.
  ///
  /// In en, this message translates to:
  /// **'Load Sample'**
  String get dialogLoadSampleAction;

  /// No description provided for @dialogClearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All Schedule Data?'**
  String get dialogClearAllTitle;

  /// No description provided for @dialogClearAllBody.
  ///
  /// In en, this message translates to:
  /// **'Removes all local events, tasks, bookings, and routines. Your availability hours will be kept.'**
  String get dialogClearAllBody;

  /// No description provided for @dialogClearAllAction.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get dialogClearAllAction;

  /// No description provided for @subtitleBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get subtitleBooking;

  /// No description provided for @subtitleRecurringRoutine.
  ///
  /// In en, this message translates to:
  /// **'Recurring routine'**
  String get subtitleRecurringRoutine;

  /// No description provided for @clearDayButton.
  ///
  /// In en, this message translates to:
  /// **'Clear Day'**
  String get clearDayButton;

  /// No description provided for @clearWeekButton.
  ///
  /// In en, this message translates to:
  /// **'Clear Week'**
  String get clearWeekButton;

  /// No description provided for @restoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreButton;

  /// No description provided for @clearedDayBanner.
  ///
  /// In en, this message translates to:
  /// **'Cleared {date}'**
  String clearedDayBanner(String date);

  /// No description provided for @clearedWeekBanner.
  ///
  /// In en, this message translates to:
  /// **'Cleared week of {date}'**
  String clearedWeekBanner(String date);

  /// No description provided for @clearedAllBanner.
  ///
  /// In en, this message translates to:
  /// **'Cleared all schedule data'**
  String get clearedAllBanner;

  /// No description provided for @settingsRestoreCleared.
  ///
  /// In en, this message translates to:
  /// **'Restore Last Cleared Schedule'**
  String get settingsRestoreCleared;

  /// No description provided for @routineFrequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get routineFrequencyWeekly;

  /// No description provided for @routineFrequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get routineFrequencyMonthly;

  /// No description provided for @routineMonthlyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get routineMonthlyPrefix;

  /// No description provided for @routineMonthlySelected.
  ///
  /// In en, this message translates to:
  /// **'Selected days: {days}'**
  String routineMonthlySelected(String days);

  /// No description provided for @todayTimedTasksNote.
  ///
  /// In en, this message translates to:
  /// **'Timed tasks appear in the timeline above. Tap “+ Add Task” to add an untimed task.'**
  String get todayTimedTasksNote;

  /// No description provided for @calendarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendars'**
  String get calendarsTitle;

  /// No description provided for @calendarsManageButton.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get calendarsManageButton;

  /// No description provided for @calendarsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get calendarsShowAll;

  /// No description provided for @calendarsShowOnly.
  ///
  /// In en, this message translates to:
  /// **'Only'**
  String get calendarsShowOnly;

  /// No description provided for @calendarsVisibleSummary.
  ///
  /// In en, this message translates to:
  /// **'{visible} of {total} shown'**
  String calendarsVisibleSummary(int visible, int total);

  /// No description provided for @calendarsListHeader.
  ///
  /// In en, this message translates to:
  /// **'MY CALENDARS'**
  String get calendarsListHeader;

  /// No description provided for @calendarsListFooter.
  ///
  /// In en, this message translates to:
  /// **'Toggle any calendars on or off to choose which ones appear on Today and Calendar. Long-press a calendar chip to show only that one.'**
  String get calendarsListFooter;

  /// No description provided for @calendarsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Calendar'**
  String get calendarsNewTitle;

  /// No description provided for @calendarsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Calendar'**
  String get calendarsEditTitle;

  /// No description provided for @calendarsAddButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Calendar'**
  String get calendarsAddButton;

  /// No description provided for @calendarsNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Calendar name (e.g. Study, Side Project)'**
  String get calendarsNamePlaceholder;

  /// No description provided for @calendarsDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Calendar'**
  String get calendarsDeleteButton;

  /// No description provided for @calendarsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Calendar?'**
  String get calendarsDeleteConfirmTitle;

  /// No description provided for @calendarsDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Items in “{name}” will be moved to another calendar so nothing is lost.'**
  String calendarsDeleteConfirmBody(String name);

  /// No description provided for @entryCalendarLabel.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get entryCalendarLabel;

  /// No description provided for @settingsCalendarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendars'**
  String get settingsCalendarsTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
