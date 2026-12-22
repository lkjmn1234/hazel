import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/booking.dart';
import '../models/schedule_item.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import 'create_entry_sheet.dart';

/// Displays an iOS modal bottom sheet inspecting any [TimelineEntry] with
/// quick completion, booking status, edit, and delete controls.
Future<void> showEntryDetailSheet(
  BuildContext context, {
  required ScheduleController controller,
  required TimelineEntry entry,
}) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (sheetContext) => _EntryDetailSheet(
      controller: controller,
      entry: entry,
    ),
  );
}

class _EntryDetailSheet extends StatelessWidget {
  const _EntryDetailSheet({
    required this.controller,
    required this.entry,
  });

  final ScheduleController controller;
  final TimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = entry.colorTag.color;
    final calendar = controller.calendarById(entry.calendarId);
    final dateText = HazelDateFormat.fullDateWithYear(context, entry.startTime);
    final timeText = entry.isAllDay
        ? l10n.labelAllDay
        : '${HazelDateFormat.time(context, entry.startTime)} – ${HazelDateFormat.time(context, entry.endTime)} (${HazelDateFormat.duration(context, entry.durationMinutes)})';

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        child: Container(
          color: HazelTheme.groupedBg(context),
          child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: HazelTheme.separator(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.timelineSourceLabel(entry.source).toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            entry.title,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: HazelTheme.label(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: HazelTheme.tertiaryLabel(context),
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: HazelTheme.cardDecoration(context, radius: 14),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: CupertinoIcons.calendar,
                        label: dateText,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: CupertinoIcons.clock,
                        label: timeText,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: CupertinoIcons.square_stack_3d_up,
                        iconColor: calendar.colorTag.color,
                        label: '${l10n.entryCalendarLabel} · ${calendar.name}',
                      ),
                      if (entry.scheduleItem != null &&
                          entry.scheduleItem!.location.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: CupertinoIcons.location,
                          label: entry.scheduleItem!.location,
                        ),
                      ],
                      if (entry.booking != null &&
                          entry.booking!.withWhom.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: CupertinoIcons.location,
                          label: entry.booking!.withWhom,
                        ),
                      ],
                      if (entry.booking != null &&
                          entry.booking!.contact.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: CupertinoIcons.person_crop_circle,
                          label: entry.booking!.contact,
                        ),
                      ],
                      if (entry.scheduleItem != null &&
                          entry.scheduleItem!.recurrence !=
                              RecurrenceRule.none) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: CupertinoIcons.repeat,
                          label: l10n.recurrenceLabel(
                            entry.scheduleItem!.recurrence,
                          ),
                        ),
                      ],
                      if (entry.blocksBookings) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: CupertinoIcons.lock_shield_fill,
                          label: l10n.detailProtectedLabel,
                        ),
                      ],
                      if (_resolvedNotes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: CupertinoIcons.doc_text,
                          label: _resolvedNotes,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _buildActions(context),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  String get _resolvedNotes {
    if (entry.scheduleItem != null) return entry.scheduleItem!.notes;
    if (entry.booking != null) return entry.booking!.notes;
    if (entry.routine != null) return entry.routine!.notes;
    return '';
  }

  Widget _buildActions(BuildContext context) {
    final l10n = context.l10n;
    final booking = entry.booking;
    final item = entry.scheduleItem;
    final routine = entry.routine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entry.canToggleComplete) ...[
          CupertinoButton.filled(
            borderRadius: BorderRadius.circular(12),
            onPressed: () async {
              HapticFeedback.lightImpact();
              if (item != null) {
                await controller.toggleItemCompletion(item.id, entry.dateKey);
              } else if (routine != null) {
                await controller.toggleRoutineCompletion(
                  routine.id,
                  entry.dateKey,
                );
              }
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(
              entry.isCompleted ? l10n.detailMarkNotDone : l10n.actionMarkCompleted,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (booking != null) ...[
          Row(
            children: [
              if (booking.status != BookingStatus.completed)
                Expanded(
                  child: CupertinoButton.filled(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    borderRadius: BorderRadius.circular(12),
                    onPressed: () async {
                      HapticFeedback.lightImpact();
                      await controller.updateBookingStatus(
                        booking.id,
                        BookingStatus.completed,
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Text(
                      l10n.detailComplete,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              if (booking.status != BookingStatus.completed &&
                  booking.status != BookingStatus.cancelled)
                const SizedBox(width: 8),
              if (booking.status != BookingStatus.cancelled)
                Expanded(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: CupertinoColors.systemOrange
                        .resolveFrom(context)
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    onPressed: () async {
                      HapticFeedback.selectionClick();
                      await controller.updateBookingStatus(
                        booking.id,
                        BookingStatus.cancelled,
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Text(
                      l10n.detailCancelSlot,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.systemOrange.resolveFrom(
                          context,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            if (item != null) ...[
              Expanded(
                child: CupertinoButton(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  color: HazelTheme.cardBg(context),
                  borderRadius: BorderRadius.circular(12),
                  onPressed: () {
                    Navigator.of(context).pop();
                    showCreateEntrySheet(
                      context,
                      controller: controller,
                      initialDate: entry.startTime,
                      editingItem: item,
                    );
                  },
                  child: Text(
                    l10n.actionEdit,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: HazelTheme.primary(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 12),
                color: CupertinoColors.systemRed
                    .resolveFrom(context)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                onPressed: () => _confirmDelete(context),
                child: Text(
                  routine != null ? l10n.routineDeleteButton : l10n.actionDelete,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.systemRed.resolveFrom(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(
          l10n.detailDeleteTitle(l10n.timelineSourceLabel(entry.source)),
        ),
        content: Text(l10n.detailDeleteMessage(entry.title)),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (entry.scheduleItem != null) {
      await controller.deleteItem(entry.scheduleItem!.id);
    } else if (entry.booking != null) {
      await controller.deleteBooking(entry.booking!.id);
    } else if (entry.routine != null) {
      await controller.deleteRoutine(entry.routine!.id);
    }
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: iconColor ?? HazelTheme.secondaryLabel(context),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.35,
              color: HazelTheme.label(context),
            ),
          ),
        ),
      ],
    );
  }
}
