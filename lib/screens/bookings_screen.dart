import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/booking.dart';
import '../models/schedule_calendar.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import '../widgets/empty_state.dart';

enum _BookingsTabMode {
  appointments,
  bookSlot,
  availability;

  String localizedLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      _BookingsTabMode.appointments => l10n.bookingsAppointments,
      _BookingsTabMode.bookSlot => l10n.bookingsBookSlot,
      _BookingsTabMode.availability => l10n.bookingsAvailability,
    };
  }
}

/// General-purpose booking hub: manage any appointment or reservation,
/// freely input your own booking into conflict-free open slots, and configure
/// bookable days/hours/buffers.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  _BookingsTabMode _tabMode = _BookingsTabMode.appointments;
  int _durationMinutes = 60;
  HazelColorTag _colorTag = HazelColorTag.pink;
  String? _selectedCalendarId;
  late DateTime _bookingDate;
  TimeSlot? _selectedSlot;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _withWhomController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bookingDate = ScheduleEngine.dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _withWhomController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmSlotBooking(BuildContext context) async {
    final l10n = context.l10n;
    final slot = _selectedSlot;
    final title = _titleController.text.trim();
    if (title.isEmpty || slot == null) {
      await showCupertinoDialog<void>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          title: Text(l10n.dialogMissingDetails),
          content: Text(
            title.isEmpty
                ? l10n.dialogEnterBookingTitle
                : l10n.dialogSelectSlotFirst,
          ),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.actionOk),
            ),
          ],
        ),
      );
      return;
    }

    final selectedCalendar = widget.controller.calendarById(
      _selectedCalendarId ?? widget.controller.defaultCalendarId,
    );
    await widget.controller.createBooking(
      title: title,
      withWhom: _withWhomController.text.trim(),
      contact: _contactController.text.trim(),
      startTime: slot.startTime,
      durationMinutes: _durationMinutes,
      notes: _notesController.text.trim(),
      colorTag: _colorTag,
      calendarId: selectedCalendar.id,
    );

    HapticFeedback.lightImpact();
    _titleController.clear();
    _withWhomController.clear();
    _contactController.clear();
    _notesController.clear();

    if (!context.mounted) return;
    setState(() {
      _selectedSlot = null;
      _tabMode = _BookingsTabMode.appointments;
    });

    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.dialogBookingConfirmed),
        content: Text(
          l10n.dialogBookingConfirmedBody(
            title,
            HazelDateFormat.bookingDateTime(context, slot.startTime),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionDone),
          ),
        ],
      ),
    );
  }

  Future<void> _showBookingActions(
    BuildContext context,
    Booking booking,
  ) async {
    final l10n = context.l10n;
    final header = booking.withWhom.isNotEmpty
        ? '${booking.title} · ${booking.withWhom}'
        : booking.title;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        title: Text(header),
        message: Text(
          HazelDateFormat.bookingDateTime(context, booking.startTime),
        ),
        actions: [
          if (booking.status != BookingStatus.confirmed)
            CupertinoActionSheetAction(
              onPressed: () {
                widget.controller.updateBookingStatus(
                  booking.id,
                  BookingStatus.confirmed,
                );
                Navigator.of(popupContext).pop();
              },
              child: Text(l10n.actionMarkConfirmed),
            ),
          if (booking.status != BookingStatus.completed)
            CupertinoActionSheetAction(
              onPressed: () {
                widget.controller.updateBookingStatus(
                  booking.id,
                  BookingStatus.completed,
                );
                Navigator.of(popupContext).pop();
              },
              child: Text(l10n.actionMarkCompleted),
            ),
          if (booking.status != BookingStatus.cancelled)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                widget.controller.updateBookingStatus(
                  booking.id,
                  BookingStatus.cancelled,
                );
                Navigator.of(popupContext).pop();
              },
              child: Text(l10n.actionCancelAppointment),
            ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              widget.controller.deleteBooking(booking.id);
              Navigator.of(popupContext).pop();
            },
            child: Text(l10n.actionDeleteBooking),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(popupContext).pop(),
          child: Text(l10n.actionClose),
        ),
      ),
    );
  }

  Future<void> _pickWorkingTime(
    BuildContext context, {
    required bool isStart,
  }) async {
    final l10n = context.l10n;
    final settings = widget.controller.availability;
    final initialMinute = isStart ? settings.startMinute : settings.endMinute;
    var temp = DateTime(2026, 1, 1, initialMinute ~/ 60, initialMinute % 60);

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => Container(
        height: 270,
        color: HazelTheme.cardBg(popupContext),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(popupContext).pop(),
                    child: Text(l10n.actionCancel),
                  ),
                  Text(
                    isStart
                        ? l10n.availabilityStartOfDay
                        : l10n.availabilityEndOfDay,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: HazelTheme.label(popupContext),
                    ),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      final mins = temp.hour * 60 + temp.minute;
                      if (isStart) {
                        final end = settings.endMinute <= mins + 60
                            ? (mins + 120).clamp(60, 23 * 60)
                            : settings.endMinute;
                        widget.controller.updateAvailability(
                          settings.copyWith(startMinute: mins, endMinute: end),
                        );
                      } else {
                        final validEnd = mins <= settings.startMinute + 60
                            ? (settings.startMinute + 60).clamp(60, 23 * 60)
                            : mins;
                        widget.controller.updateAvailability(
                          settings.copyWith(endMinute: validEnd),
                        );
                      }
                      Navigator.of(popupContext).pop();
                    },
                    child: Text(
                      l10n.actionDone,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  minuteInterval: 15,
                  initialDateTime: temp,
                  onDateTimeChanged: (val) => temp = val,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final l10n = context.l10n;
        return CupertinoPageScaffold(
          backgroundColor: HazelTheme.groupedBg(context),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                transitionBetweenRoutes: false,
                largeTitle: Text(l10n.tabBookings),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() => _tabMode = _BookingsTabMode.bookSlot);
                  },
                  child: const Icon(CupertinoIcons.plus, size: 24),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: SizedBox(
                        width: double.infinity,
                        child:
                            CupertinoSlidingSegmentedControl<_BookingsTabMode>(
                          groupValue: _tabMode,
                          onValueChanged: (mode) {
                            if (mode != null) {
                              HapticFeedback.selectionClick();
                              setState(() => _tabMode = mode);
                            }
                          },
                          children: {
                            for (final mode in _BookingsTabMode.values)
                              mode: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    mode.localizedLabel(context),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          },
                        ),
                      ),
                    ),
                    switch (_tabMode) {
                      _BookingsTabMode.appointments => _buildBookingsList(
                        context,
                      ),
                      _BookingsTabMode.bookSlot => _buildSlotBooker(context),
                      _BookingsTabMode.availability => _buildAvailabilityView(
                        context,
                      ),
                    },
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookingsList(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final sorted = List<Booking>.from(widget.controller.bookings)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final upcoming = sorted
        .where(
          (b) =>
              b.endTime.isAfter(now) &&
              b.status != BookingStatus.cancelled &&
              b.status != BookingStatus.completed,
        )
        .toList();
    final history = sorted
        .where((b) => !upcoming.contains(b))
        .toList()
        .reversed
        .toList();

    if (sorted.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: EmptyStateCard(
          icon: CupertinoIcons.calendar_badge_plus,
          title: l10n.bookingsEmptyTitle,
          subtitle: l10n.bookingsEmptySubtitle,
          actionLabel: l10n.bookingsEmptyAction,
          onAction: () => setState(() => _tabMode = _BookingsTabMode.bookSlot),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            title: l10n.bookingsUpcomingHeader(upcoming.length),
            actionText: l10n.bookingsBookSlotShort,
            onAction: () =>
                setState(() => _tabMode = _BookingsTabMode.bookSlot),
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: HazelTheme.cardDecoration(context, radius: 14),
              child: Text(
                l10n.bookingsNoUpcoming,
                style: TextStyle(
                  fontSize: 14,
                  color: HazelTheme.secondaryLabel(context),
                ),
              ),
            )
          else
            ...upcoming.map(
              (b) => _BookingCard(
                booking: b,
                calendar: widget.controller.calendarById(b.calendarId),
                onTap: () => _showBookingActions(context, b),
              ),
            ),
          if (history.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionHeading(title: l10n.bookingsPastHeader(history.length)),
            const SizedBox(height: 8),
            ...history.map(
              (b) => _BookingCard(
                booking: b,
                calendar: widget.controller.calendarById(b.calendarId),
                onTap: () => _showBookingActions(context, b),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlotBooker(BuildContext context) {
    final l10n = context.l10n;
    final selectedCalendar = widget.controller.calendarById(
      _selectedCalendarId ?? widget.controller.defaultCalendarId,
    );
    final today = ScheduleEngine.dateOnly(DateTime.now());
    final nextDays = List<DateTime>.generate(
      14,
      (i) => today.add(Duration(days: i)),
    );
    final slots = widget.controller.computeAvailableSlots(
      day: _bookingDate,
      durationMinutes: _durationMinutes,
    );

    if (_selectedSlot != null &&
        !slots.any((s) => s.startTime == _selectedSlot!.startTime)) {
      _selectedSlot = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeading(title: l10n.bookingsStepDetails),
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: HazelTheme.cardDecoration(context, radius: 14),
          child: Column(
            children: [
              CupertinoTextField.borderless(
                controller: _titleController,
                placeholder: l10n.placeholderBookingTitle,
                textCapitalization: TextCapitalization.sentences,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
              Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: HazelTheme.separator(context).withValues(alpha: 0.5),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<int>(
                    groupValue: _durationMinutes,
                    onValueChanged: (val) {
                      if (val != null) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _durationMinutes = val;
                          _selectedSlot = null;
                        });
                      }
                    },
                    children: const {
                      30: Text('30m'),
                      45: Text('45m'),
                      60: Text('1h'),
                      90: Text('1.5h'),
                      120: Text('2h'),
                    },
                  ),
                ),
              ),
              Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: HazelTheme.separator(context).withValues(alpha: 0.5),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showCupertinoModalPopup<void>(
                  context: context,
                  builder: (popupContext) => CupertinoActionSheet(
                    title: Text(l10n.entryCalendarLabel),
                    actions: widget.controller.calendars
                        .map(
                          (cal) => CupertinoActionSheetAction(
                            onPressed: () {
                              setState(() {
                                _selectedCalendarId = cal.id;
                                _colorTag = cal.colorTag;
                              });
                              Navigator.of(popupContext).pop();
                            },
                            child: Text(cal.name),
                          ),
                        )
                        .toList(),
                    cancelButton: CupertinoActionSheetAction(
                      isDefaultAction: true,
                      onPressed: () => Navigator.of(popupContext).pop(),
                      child: Text(l10n.actionCancel),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Text(
                        l10n.entryCalendarLabel,
                        style: TextStyle(
                          fontSize: 15,
                          color: HazelTheme.label(context),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: selectedCalendar.colorTag.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          selectedCalendar.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: HazelTheme.secondaryLabel(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        CupertinoIcons.chevron_forward,
                        size: 15,
                        color: HazelTheme.tertiaryLabel(context),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: HazelTheme.separator(context).withValues(alpha: 0.5),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: HazelColorTag.values.map((tag) {
                    final selected = tag == _colorTag;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _colorTag = tag);
                      },
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: tag.color,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: HazelTheme.label(context),
                                  width: 2.2,
                                )
                              : null,
                        ),
                        child: selected
                            ? const Icon(
                                CupertinoIcons.checkmark,
                                size: 13,
                                color: CupertinoColors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeading(title: l10n.bookingsStepChooseDate),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: nextDays.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final day = nextDays[index];
              final isSelected = ScheduleEngine.isSameDay(day, _bookingDate);
              final daySlots = widget.controller.computeAvailableSlots(
                day: day,
                durationMinutes: _durationMinutes,
              );
              final hasSlots = daySlots.isNotEmpty;

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _bookingDate = day;
                    _selectedSlot = null;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 60,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: isSelected
                      ? BoxDecoration(
                          color: HazelTheme.primary(context),
                          borderRadius: BorderRadius.circular(14),
                        )
                      : HazelTheme.cardDecoration(context, radius: 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        HazelDateFormat.weekdayShort(context, day.weekday),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? CupertinoColors.white.withValues(alpha: 0.85)
                              : HazelTheme.secondaryLabel(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? CupertinoColors.white
                              : (hasSlots
                                    ? HazelTheme.label(context)
                                    : HazelTheme.tertiaryLabel(context)),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasSlots
                            ? l10n.bookingsSlotsOpen(daySlots.length)
                            : l10n.bookingsSlotsFull,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? CupertinoColors.white.withValues(alpha: 0.9)
                              : (hasSlots
                                    ? HazelTheme.primary(context)
                                    : HazelTheme.tertiaryLabel(context)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeading(
            title: l10n.bookingsStepSlots(
              HazelDateFormat.shortMonthDay(
                context,
                _bookingDate,
              ).toUpperCase(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: slots.isEmpty
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: HazelTheme.cardDecoration(context, radius: 14),
                  child: Text(
                    l10n.bookingsNoSlotsOnDate(
                      HazelDateFormat.fullDayHeading(context, _bookingDate),
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: HazelTheme.secondaryLabel(context),
                    ),
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((slot) {
                    final selected =
                        _selectedSlot?.startTime == slot.startTime;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedSlot = slot);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: selected
                            ? BoxDecoration(
                                color: HazelTheme.primary(context),
                                borderRadius: BorderRadius.circular(12),
                              )
                            : HazelTheme.cardDecoration(context, radius: 12),
                        child: Text(
                          HazelDateFormat.time(context, slot.startTime),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? CupertinoColors.white
                                : HazelTheme.label(context),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeading(title: l10n.bookingsStepOptionalDetails),
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: HazelTheme.cardDecoration(context, radius: 14),
          child: Column(
            children: [
              CupertinoTextField.borderless(
                controller: _withWhomController,
                placeholder: l10n.placeholderBookingWith,
                textCapitalization: TextCapitalization.words,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
              Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: HazelTheme.separator(context).withValues(alpha: 0.5),
              ),
              CupertinoTextField.borderless(
                controller: _contactController,
                placeholder: l10n.placeholderBookingContact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
              Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: HazelTheme.separator(context).withValues(alpha: 0.5),
              ),
              CupertinoTextField.borderless(
                controller: _notesController,
                placeholder: l10n.placeholderBookingAgenda,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: SizedBox(
            width: double.infinity,
            child: CupertinoButton.filled(
              borderRadius: BorderRadius.circular(14),
              onPressed: () => _confirmSlotBooking(context),
              child: Text(
                _selectedSlot == null
                    ? l10n.confirmBookingButton
                    : l10n.bookAtDateTimeButton(
                        HazelDateFormat.shortDateTime(
                          context,
                          _selectedSlot!.startTime,
                        ),
                      ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilityView(BuildContext context) {
    final l10n = context.l10n;
    final settings = widget.controller.availability;
    const weekdays = <int>[1, 2, 3, 4, 5, 6, 7];

    return Column(
      children: [
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.availabilityWorkingDays),
          footer: Text(l10n.availabilityWorkingDaysFooter),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Row(
                children: weekdays.map((dayNum) {
                  final enabled = settings.workingDays.contains(dayNum);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.5),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          final updated = List<int>.from(settings.workingDays);
                          if (enabled) {
                            updated.remove(dayNum);
                          } else {
                            updated.add(dayNum);
                            updated.sort();
                          }
                          widget.controller.updateAvailability(
                            settings.copyWith(workingDays: updated),
                          );
                        },
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: enabled
                                ? HazelTheme.primary(context)
                                : HazelTheme.tertiaryBg(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                HazelDateFormat.weekdayShort(context, dayNum),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: enabled
                                      ? CupertinoColors.white
                                      : HazelTheme.secondaryLabel(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            CupertinoListTile(
              title: Text(l10n.availabilityStartTime),
              additionalInfo: Text(
                HazelDateFormat.minutesOfDay(context, settings.startMinute),
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickWorkingTime(context, isStart: true),
            ),
            CupertinoListTile(
              title: Text(l10n.availabilityEndTime),
              additionalInfo: Text(
                HazelDateFormat.minutesOfDay(context, settings.endMinute),
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickWorkingTime(context, isStart: false),
            ),
            CupertinoListTile(
              title: Text(l10n.availabilityBuffer),
              additionalInfo: Text(l10n.minutesShort(settings.bufferMinutes)),
              trailing: const CupertinoListTileChevron(),
              onTap: () => showCupertinoModalPopup<void>(
                context: context,
                builder: (popupContext) => CupertinoActionSheet(
                  title: Text(l10n.availabilityBuffer),
                  actions: [0, 10, 15, 30]
                      .map(
                        (mins) => CupertinoActionSheetAction(
                          onPressed: () {
                            widget.controller.updateAvailability(
                              settings.copyWith(bufferMinutes: mins),
                            );
                            Navigator.of(popupContext).pop();
                          },
                          child: Text(
                            mins == 0
                                ? l10n.availabilityNoBuffer
                                : l10n.minutesLong(mins),
                          ),
                        ),
                      )
                      .toList(),
                  cancelButton: CupertinoActionSheetAction(
                    isDefaultAction: true,
                    onPressed: () => Navigator.of(popupContext).pop(),
                    child: Text(l10n.actionCancel),
                  ),
                ),
              ),
            ),
            CupertinoListTile(
              title: Text(l10n.availabilitySlotInterval),
              additionalInfo: Text(
                l10n.minutesShort(settings.slotIntervalMinutes),
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => showCupertinoModalPopup<void>(
                context: context,
                builder: (popupContext) => CupertinoActionSheet(
                  title: Text(l10n.availabilitySlotInterval),
                  actions: [15, 30, 60]
                      .map(
                        (mins) => CupertinoActionSheetAction(
                          onPressed: () {
                            widget.controller.updateAvailability(
                              settings.copyWith(slotIntervalMinutes: mins),
                            );
                            Navigator.of(popupContext).pop();
                          },
                          child: Text(l10n.minutesLong(mins)),
                        ),
                      )
                      .toList(),
                  cancelButton: CupertinoActionSheetAction(
                    isDefaultAction: true,
                    onPressed: () => Navigator.of(popupContext).pop(),
                    child: Text(l10n.actionCancel),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.onTap,
    this.calendar,
  });

  final Booking booking;
  final VoidCallback onTap;
  final ScheduleCalendar? calendar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statusColor = switch (booking.status) {
      BookingStatus.confirmed => HazelTheme.primary(context),
      BookingStatus.pending => CupertinoColors.systemOrange.resolveFrom(
        context,
      ),
      BookingStatus.completed => CupertinoColors.systemGreen.resolveFrom(
        context,
      ),
      BookingStatus.cancelled => CupertinoColors.systemRed.resolveFrom(context),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: HazelTheme.cardDecoration(context, radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: booking.colorTag.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: HazelTheme.label(context),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.bookingStatusLabel(booking.status),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            if (booking.withWhom.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${booking.withWhom} · ${HazelDateFormat.duration(context, booking.durationMinutes)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: HazelTheme.label(context),
                ),
              ),
            ],
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(
                  CupertinoIcons.clock,
                  size: 13.5,
                  color: HazelTheme.secondaryLabel(context),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${HazelDateFormat.bookingDateTime(context, booking.startTime)} – ${HazelDateFormat.time(context, booking.endTime)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: HazelTheme.secondaryLabel(context),
                    ),
                  ),
                ),
                if (calendar != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: HazelTheme.tertiaryBg(context),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: calendar!.colorTag.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 72),
                          child: Text(
                            calendar!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: HazelTheme.secondaryLabel(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (booking.contact.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                booking.contact,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: HazelTheme.secondaryLabel(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.actionText,
    this.onAction,
  });

  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: HazelTheme.secondaryLabel(context),
            ),
          ),
        ),
        if (actionText != null && onAction != null) ...[
          const SizedBox(width: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 24),
            onPressed: onAction,
            child: Text(
              actionText!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
