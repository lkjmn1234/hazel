import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/schedule_calendar.dart';
import '../models/schedule_item.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import 'hazel_modal_route.dart';

enum CreateEntryMode {
  event,
  memo,
  task,
  booking;

  String localizedLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      CreateEntryMode.event => l10n.kindEvent,
      CreateEntryMode.memo => l10n.kindMemo,
      CreateEntryMode.task => l10n.kindTask,
      CreateEntryMode.booking => l10n.kindBooking,
    };
  }
}

/// Presents a native iOS full-screen modal sheet to create or edit an Event,
/// Focus Time Block, Task, or custom Booking with real-time conflict warnings.
Future<void> showCreateEntrySheet(
  BuildContext context, {
  required ScheduleController controller,
  required DateTime initialDate,
  CreateEntryMode initialMode = CreateEntryMode.event,
  ScheduleItem? editingItem,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    hazelModalRoute<void>(
      builder: (_) => _CreateEntrySheet(
        controller: controller,
        initialDate: initialDate,
        initialMode: initialMode,
        editingItem: editingItem,
      ),
    ),
  );
}

class _CreateEntrySheet extends StatefulWidget {
  const _CreateEntrySheet({
    required this.controller,
    required this.initialDate,
    required this.initialMode,
    this.editingItem,
  });

  final ScheduleController controller;
  final DateTime initialDate;
  final CreateEntryMode initialMode;
  final ScheduleItem? editingItem;

  @override
  State<_CreateEntrySheet> createState() => _CreateEntrySheetState();
}

class _CreateEntrySheetState extends State<_CreateEntrySheet> {
  late CreateEntryMode _mode;
  late TextEditingController _titleController;
  late TextEditingController _locationController;
  late TextEditingController _notesController;
  late TextEditingController _withWhomController;
  late TextEditingController _contactController;

  late DateTime _startTime;
  late DateTime _endTime;
  late bool _isAllDay;
  late bool _blocksBookings;
  late HazelColorTag _colorTag;
  late String _calendarId;
  late RecurrenceRule _recurrence;
  late ReminderLead _reminder;
  String? _validationError;

  bool get _isEditing => widget.editingItem != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingItem;
    if (editing != null) {
      _mode = switch (editing.kind) {
        ScheduleItemKind.event => CreateEntryMode.event,
        ScheduleItemKind.memo => CreateEntryMode.memo,
        ScheduleItemKind.task => CreateEntryMode.task,
      };
      _titleController = TextEditingController(text: editing.title);
      _locationController = TextEditingController(text: editing.location);
      _notesController = TextEditingController(text: editing.notes);
      _startTime = editing.startTime;
      _endTime = editing.endTime;
      _isAllDay = editing.isAllDay;
      _blocksBookings = editing.blocksBookings;
      _colorTag = editing.colorTag;
      _calendarId = editing.calendarId;
      _recurrence = editing.recurrence;
      _reminder = editing.reminder;
    } else {
      _mode = widget.initialMode;
      _titleController = TextEditingController();
      _locationController = TextEditingController();
      _notesController = TextEditingController();
      final base = ScheduleEngine.dateOnly(widget.initialDate);
      final now = DateTime.now();
      final defaultHour = ScheduleEngine.isSameDay(base, now)
          ? (now.hour + 1).clamp(9, 20)
          : 10;
      _startTime = DateTime(base.year, base.month, base.day, defaultHour, 0);
      _endTime = _startTime.add(const Duration(minutes: 60));
      _isAllDay = _mode == CreateEntryMode.memo;
      _blocksBookings =
          _mode != CreateEntryMode.task && _mode != CreateEntryMode.memo;
      _calendarId = widget.controller.defaultCalendarId;
      _colorTag = _defaultColorFor(_mode);
      _recurrence = RecurrenceRule.none;
      _reminder = _mode == CreateEntryMode.memo
          ? ReminderLead.none
          : widget.controller.defaultReminder;
    }

    _withWhomController = TextEditingController();
    _contactController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    _withWhomController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  HazelColorTag _defaultColorFor(CreateEntryMode mode) {
    return switch (mode) {
      CreateEntryMode.event => HazelColorTag.blue,
      CreateEntryMode.memo => HazelColorTag.pink,
      CreateEntryMode.task => HazelColorTag.orange,
      CreateEntryMode.booking => HazelColorTag.pink,
    };
  }

  void _onModeChanged(CreateEntryMode next) {
    HapticFeedback.selectionClick();
    setState(() {
      _mode = next;
      _validationError = null;
      _colorTag = _defaultColorFor(next);
      _isAllDay = next == CreateEntryMode.memo;
      _blocksBookings =
          next != CreateEntryMode.task && next != CreateEntryMode.memo;
      if (next == CreateEntryMode.memo) {
        _reminder = ReminderLead.none;
      }
    });
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final l10n = context.l10n;
    final initial = isStart ? _startTime : _endTime;
    var temp = initial;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => Container(
        height: 280,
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
                        ? l10n.availabilityStartTime
                        : l10n.availabilityEndTime,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: HazelTheme.label(popupContext),
                    ),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      setState(() {
                        if (isStart) {
                          final delta = _endTime.difference(_startTime);
                          _startTime = temp;
                          final minDuration = delta.inMinutes >= 15
                              ? delta
                              : const Duration(minutes: 30);
                          _endTime = _startTime.add(minDuration);
                        } else {
                          _endTime = temp.isAfter(_startTime)
                              ? temp
                              : _startTime.add(const Duration(minutes: 30));
                        }
                      });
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
                  mode: _isAllDay && _mode != CreateEntryMode.booking
                      ? CupertinoDatePickerMode.date
                      : CupertinoDatePickerMode.dateAndTime,
                  minuteInterval: 5,
                  initialDateTime: _roundToFiveMinutes(initial),
                  onDateTimeChanged: (value) => temp = value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime _roundToFiveMinutes(DateTime dt) {
    final roundedMinute = (dt.minute ~/ 5) * 5;
    return DateTime(dt.year, dt.month, dt.day, dt.hour, roundedMinute);
  }

  Future<void> _pickOption<T>({
    required String title,
    required List<T> options,
    required String Function(T) labelOf,
    required ValueChanged<T> onSelected,
  }) async {
    final l10n = context.l10n;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        title: Text(title),
        actions: options
            .map(
              (option) => CupertinoActionSheetAction(
                onPressed: () {
                  onSelected(option);
                  Navigator.of(popupContext).pop();
                },
                child: Text(labelOf(option)),
              ),
            )
            .toList(),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(popupContext).pop(),
          child: Text(l10n.actionCancel),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _validationError = l10n.errorEnterTitle);
      return;
    }

    if (_mode == CreateEntryMode.booking) {
      final duration = _endTime.difference(_startTime).inMinutes;
      await widget.controller.createBooking(
        title: title,
        withWhom: _withWhomController.text.trim(),
        contact: _contactController.text.trim(),
        startTime: _startTime,
        durationMinutes: duration >= 15 ? duration : 30,
        notes: _notesController.text.trim(),
        colorTag: _colorTag,
        calendarId: _calendarId,
      );
    } else {
      final kind = switch (_mode) {
        CreateEntryMode.event => ScheduleItemKind.event,
        CreateEntryMode.memo => ScheduleItemKind.memo,
        CreateEntryMode.task => ScheduleItemKind.task,
        CreateEntryMode.booking => ScheduleItemKind.event,
      };
      final item = ScheduleItem(
        id: widget.editingItem?.id ?? '',
        title: title,
        kind: kind,
        startTime: _startTime,
        endTime: _endTime.isAfter(_startTime)
            ? _endTime
            : _startTime.add(const Duration(minutes: 30)),
        isAllDay: _isAllDay,
        location: _locationController.text.trim(),
        notes: _notesController.text.trim(),
        colorTag: _colorTag,
        calendarId: _calendarId,
        recurrence: _recurrence,
        reminder: _reminder,
        blocksBookings: _blocksBookings,
        completedDateKeys:
            widget.editingItem?.completedDateKeys ?? const <String>[],
        excludedDateKeys:
            widget.editingItem?.excludedDateKeys ?? const <String>[],
      );
      await widget.controller.saveItem(item);
    }

    HapticFeedback.lightImpact();
    if (mounted) Navigator.of(context).pop();
  }

  Widget _buildCalendarPickerTile(BuildContext context) {
    final l10n = context.l10n;
    final cal = widget.controller.calendarById(_calendarId);
    return CupertinoListTile(
      title: Text(l10n.entryCalendarLabel),
      additionalInfo: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: cal.colorTag.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              cal.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
      trailing: const CupertinoListTileChevron(),
      onTap: () => _pickOption<ScheduleCalendar>(
        title: l10n.entryCalendarLabel,
        options: widget.controller.calendars,
        labelOf: (c) => c.name,
        onSelected: (selected) {
          setState(() {
            _calendarId = selected.id;
            if (!_isEditing) {
              _colorTag = selected.colorTag;
            }
          });
        },
      ),
    );
  }

  Widget _buildColorPickerRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: tag.color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(
                        color: HazelTheme.label(context),
                        width: 2.5,
                      )
                    : null,
              ),
              child: selected
                  ? const Icon(
                      CupertinoIcons.checkmark,
                      size: 14,
                      color: CupertinoColors.white,
                    )
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final conflicts = _isAllDay || _mode == CreateEntryMode.task
        ? const <TimelineEntry>[]
        : widget.controller.findConflicts(
            start: _startTime,
            end: _endTime,
            excludeSourceId: widget.editingItem?.id,
          );

    return CupertinoPageScaffold(
      backgroundColor: HazelTheme.groupedBg(context),
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        backgroundColor: HazelTheme.barBg(context),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        middle: Text(
          _isEditing
              ? l10n.entryEditTitle(_mode.localizedLabel(context))
              : l10n.entryNewTitle,
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: Text(
            _isEditing ? l10n.actionSave : l10n.actionAdd,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            if (!_isEditing)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: CupertinoSlidingSegmentedControl<CreateEntryMode>(
                  groupValue: _mode,
                  onValueChanged: (value) {
                    if (value != null) _onModeChanged(value);
                  },
                  children: {
                    for (final mode in CreateEntryMode.values)
                      mode: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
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
            if (_validationError != null)
              _CalloutBanner(
                icon: CupertinoIcons.exclamationmark_circle_fill,
                color: CupertinoColors.systemRed.resolveFrom(context),
                message: _validationError!,
              ),
            if (conflicts.isNotEmpty)
              _CalloutBanner(
                icon: CupertinoIcons.exclamationmark_triangle_fill,
                color: CupertinoColors.systemOrange.resolveFrom(context),
                message: l10n.conflictOverlapWarning(
                  conflicts.first.title,
                  '${HazelDateFormat.time(context, conflicts.first.startTime)}–${HazelDateFormat.time(context, conflicts.first.endTime)}',
                ),
              ),
            if (_mode == CreateEntryMode.booking)
              _buildBookingForm(context)
            else
              _buildScheduleForm(context),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleForm(BuildContext context) {
    final l10n = context.l10n;
    String formatDt(DateTime dt) => _isAllDay
        ? HazelDateFormat.shortDateWithYear(context, dt)
        : HazelDateFormat.shortDateTime(context, dt);

    Widget infoText(String text) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 165),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
      ),
    );

    return Column(
      children: [
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          children: [
            CupertinoTextFormFieldRow(
              controller: _titleController,
              placeholder: switch (_mode) {
                CreateEntryMode.event => l10n.placeholderEventTitle,
                CreateEntryMode.memo => l10n.placeholderMemoTitle,
                CreateEntryMode.task => l10n.placeholderTaskTitle,
                CreateEntryMode.booking => l10n.placeholderBookingTitle,
              },
              textCapitalization: TextCapitalization.sentences,
              autofocus: !kIsWeb && !_isEditing,
            ),
            if (_mode == CreateEntryMode.event)
              CupertinoTextFormFieldRow(
                controller: _locationController,
                placeholder: l10n.placeholderLocation,
              ),
            if (_mode == CreateEntryMode.memo)
              CupertinoTextFormFieldRow(
                controller: _notesController,
                placeholder: l10n.placeholderMemoBody,
                maxLines: 4,
              ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.entryScheduleHeader),
          children: [
            if (_mode == CreateEntryMode.event)
              CupertinoListTile(
                title: Text(l10n.entryAllDay),
                trailing: CupertinoSwitch(
                  activeTrackColor: HazelTheme.primary(context),
                  value: _isAllDay,
                  onChanged: (value) => setState(() => _isAllDay = value),
                ),
              ),
            if (_mode == CreateEntryMode.memo || _mode == CreateEntryMode.task)
              CupertinoListTile(
                title: Text(l10n.entryPinToTime),
                trailing: CupertinoSwitch(
                  activeTrackColor: HazelTheme.primary(context),
                  value: !_isAllDay,
                  onChanged: (pinned) => setState(() => _isAllDay = !pinned),
                ),
              ),
            CupertinoListTile(
              title: Text(l10n.entryStarts),
              additionalInfo: infoText(formatDt(_startTime)),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickDateTime(isStart: true),
            ),
            if (!_isAllDay)
              CupertinoListTile(
                title: Text(l10n.entryEnds),
                additionalInfo: infoText(formatDt(_endTime)),
                trailing: const CupertinoListTileChevron(),
                onTap: () => _pickDateTime(isStart: false),
              ),
            CupertinoListTile(
              title: Text(l10n.entryRepeat),
              additionalInfo: infoText(l10n.recurrenceLabel(_recurrence)),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickOption<RecurrenceRule>(
                title: l10n.entryRepeat,
                options: RecurrenceRule.values,
                labelOf: l10n.recurrenceLabel,
                onSelected: (r) => setState(() => _recurrence = r),
              ),
            ),
            CupertinoListTile(
              title: Text(l10n.entryAlert),
              additionalInfo: infoText(l10n.reminderLabel(_reminder)),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickOption<ReminderLead>(
                title: l10n.entryReminderAlert,
                options: ReminderLead.values,
                labelOf: l10n.reminderLabel,
                onSelected: (r) => setState(() => _reminder = r),
              ),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.entryProtectionHeader),
          children: [
            CupertinoListTile(
              title: Text(l10n.entryBlockBookings),
              subtitle: Text(l10n.entryBlockBookingsSubtitle),
              trailing: CupertinoSwitch(
                activeTrackColor: HazelTheme.primary(context),
                value: _blocksBookings,
                onChanged: (value) => setState(() => _blocksBookings = value),
              ),
            ),
            _buildCalendarPickerTile(context),
            _buildColorPickerRow(context),
          ],
        ),
        if (_mode != CreateEntryMode.memo)
          CupertinoListSection.insetGrouped(
            backgroundColor: HazelTheme.groupedBg(context),
            decoration: HazelTheme.sectionDecoration(context),
            header: Text(l10n.routineNotesHeader),
            children: [
              CupertinoTextFormFieldRow(
                controller: _notesController,
                placeholder: l10n.entryNotesPlaceholder,
                maxLines: 3,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildBookingForm(BuildContext context) {
    final l10n = context.l10n;

    Widget infoText(String text) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 165),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
      ),
    );

    return Column(
      children: [
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.entryBookingDetailsHeader),
          children: [
            CupertinoTextFormFieldRow(
              controller: _titleController,
              placeholder: l10n.placeholderBookingTitle,
              textCapitalization: TextCapitalization.sentences,
              autofocus: !kIsWeb && !_isEditing,
            ),
            CupertinoTextFormFieldRow(
              controller: _withWhomController,
              placeholder: l10n.placeholderBookingWith,
              textCapitalization: TextCapitalization.words,
            ),
            CupertinoTextFormFieldRow(
              controller: _contactController,
              placeholder: l10n.placeholderBookingContact,
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.entryBookingTimeHeader),
          children: [
            CupertinoListTile(
              title: Text(l10n.entryStarts),
              additionalInfo: infoText(
                HazelDateFormat.shortDateTime(context, _startTime),
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickDateTime(isStart: true),
            ),
            CupertinoListTile(
              title: Text(l10n.entryEnds),
              additionalInfo: infoText(
                HazelDateFormat.shortDateTime(context, _endTime),
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _pickDateTime(isStart: false),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.entryBookingColorHeader),
          children: [
            _buildCalendarPickerTile(context),
            _buildColorPickerRow(context),
          ],
        ),
        CupertinoListSection.insetGrouped(
          backgroundColor: HazelTheme.groupedBg(context),
          decoration: HazelTheme.sectionDecoration(context),
          header: Text(l10n.routineNotesHeader),
          children: [
            CupertinoTextFormFieldRow(
              controller: _notesController,
              placeholder: l10n.placeholderBookingAgenda,
              maxLines: 3,
            ),
          ],
        ),
      ],
    );
  }
}

class _CalloutBanner extends StatelessWidget {
  const _CalloutBanner({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
