import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/schedule_calendar.dart';
import '../models/schedule_item.dart';
import '../services/schedule_engine.dart';
import '../theme/hazel_theme.dart';

/// Native iOS timeline row card displaying time gutter, colored accent bar,
/// entry details, category/status pill, and interactive completion toggle.
class TimelineCard extends StatelessWidget {
  const TimelineCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.calendar,
    this.onToggleComplete,
    this.showTimeColumn = true,
    this.isHighlighted = false,
  });

  final TimelineEntry entry;
  final VoidCallback onTap;
  final ScheduleCalendar? calendar;
  final VoidCallback? onToggleComplete;
  final bool showTimeColumn;
  final bool isHighlighted;

  String _localizedSubtitle(BuildContext context) {
    final l10n = context.l10n;
    final item = entry.scheduleItem;
    if (item != null) {
      final parts = <String>[
        if (item.location.isNotEmpty) item.location,
        if (item.notes.isNotEmpty) item.notes,
        if (item.recurrence != RecurrenceRule.none)
          l10n.recurrenceLabel(item.recurrence),
      ];
      return parts.isEmpty ? l10n.itemKindLabel(item.kind) : parts.join(' · ');
    }
    final routine = entry.routine;
    if (routine != null) {
      final cat = l10n.routineCategoryLabel(routine.category);
      return routine.notes.isNotEmpty
          ? '$cat · ${routine.notes}'
          : '$cat · ${l10n.subtitleRecurringRoutine}';
    }
    final booking = entry.booking;
    if (booking != null) {
      final parts = <String>[
        if (booking.withWhom.isNotEmpty) booking.withWhom,
        if (booking.contact.isNotEmpty) booking.contact,
        if (booking.notes.isNotEmpty) booking.notes,
      ];
      return parts.isEmpty ? l10n.subtitleBooking : parts.join(' · ');
    }
    return entry.subtitle;
  }

  String? _localizedStatusBadge(BuildContext context) {
    final l10n = context.l10n;
    if (entry.booking != null) {
      return l10n.bookingStatusLabel(entry.booking!.status);
    }
    if (entry.routine != null && entry.routine!.blocksBookings) {
      return l10n.badgeProtected;
    }
    return entry.statusBadge;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = entry.colorTag.color;
    final startLabel = entry.isAllDay
        ? l10n.labelAllDay
        : HazelDateFormat.time(context, entry.startTime);
    final durationLabel = entry.isAllDay
        ? ''
        : HazelDateFormat.durationCompact(context, entry.durationMinutes);
    final badgeColor = HazelTheme.secondaryLabel(context);
    final statusBadge = _localizedStatusBadge(context);
    final subtitle = _localizedSubtitle(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTimeColumn) ...[
              SizedBox(
                width: 68,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        startLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: HazelTheme.label(context),
                        ),
                      ),
                      if (durationLabel.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          durationLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: HazelTheme.secondaryLabel(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                decoration: HazelTheme.cardDecoration(
                  context,
                  radius: 14,
                  borderColor: isHighlighted
                      ? HazelTheme.primary(context)
                      : null,
                  borderWidth: isHighlighted ? 1.8 : 0.5,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 4.5,
                      child: ColoredBox(
                        color: entry.isCompleted
                            ? accent.withValues(alpha: 0.4)
                            : accent,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.5, 11, 12, 11),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    _KindPill(
                                      label: l10n.timelineSourceLabel(
                                        entry.source,
                                      ),
                                      color: badgeColor,
                                    ),
                                    if (calendar != null)
                                      _CalendarPill(calendar: calendar!),
                                    if (statusBadge != null)
                                      _KindPill(
                                        label: statusBadge,
                                        color: HazelTheme.secondaryLabel(
                                          context,
                                        ),
                                        subtle: true,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  entry.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    decoration: entry.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: entry.isCompleted
                                        ? HazelTheme.secondaryLabel(context)
                                        : HazelTheme.label(context),
                                  ),
                                ),
                                if (subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: HazelTheme.secondaryLabel(
                                        context,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (entry.canToggleComplete &&
                              onToggleComplete != null) ...[
                            const SizedBox(width: 8),
                            CupertinoButton(
                              padding: const EdgeInsets.all(4),
                              minimumSize: const Size(34, 34),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                onToggleComplete!();
                              },
                              child: Icon(
                                entry.isCompleted
                                    ? CupertinoIcons.checkmark_circle_fill
                                    : CupertinoIcons.circle,
                                size: 24,
                                color: entry.isCompleted
                                    ? HazelTheme.primary(context)
                                    : HazelTheme.tertiaryLabel(context),
                              ),
                            ),
                          ] else ...[
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_forward,
                              size: 16,
                              color: HazelTheme.tertiaryLabel(context),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KindPill extends StatelessWidget {
  const _KindPill({
    required this.label,
    required this.color,
    this.subtle = false,
  });

  final String label;
  final Color color;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: subtle
            ? HazelTheme.tertiaryBg(context)
            : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _CalendarPill extends StatelessWidget {
  const _CalendarPill({required this.calendar});

  final ScheduleCalendar calendar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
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
              color: calendar.colorTag.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            calendar.name,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: HazelTheme.secondaryLabel(context),
            ),
          ),
        ],
      ),
    );
  }
}
