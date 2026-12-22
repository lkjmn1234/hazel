import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/schedule_calendar.dart';
import '../services/local_storage_service.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import '../widgets/calendar_filter_bar.dart';
import '../widgets/create_entry_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_detail_sheet.dart';
import '../widgets/timeline_card.dart';
import '../widgets/week_strip.dart';
import 'settings_sheet.dart';

/// Primary daily planner with pinned top Memos, one-tap Clear Day / Clear Week
/// + Undo Restore, and 4 interactive jump-to-time stat tiles.
class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final Map<String, GlobalKey> _entryKeys = <String, GlobalKey>{};
  final Map<TimelineEntrySource, int> _cycleIndex =
      <TimelineEntrySource, int>{};

  String? _highlightedKey;
  Timer? _highlightTimer;
  DateTime? _lastDate;

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }

  GlobalKey _keyFor(String id) =>
      _entryKeys.putIfAbsent(id, () => GlobalKey());

  void _scrollToKey(GlobalKey key, {String? highlightId}) {
    final targetContext = key.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        alignment: 0.22,
      );
    }
    if (highlightId != null) {
      _highlightTimer?.cancel();
      setState(() => _highlightedKey = highlightId);
      _highlightTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) {
          setState(() => _highlightedKey = null);
        }
      });
    }
  }

  void _jumpToSource({
    required TimelineEntrySource source,
    required List<TimelineEntry> candidates,
    required bool isToday,
    required DateTime now,
    required String Function(TimelineEntry) keyIdBuilder,
  }) {
    if (candidates.isEmpty) return;

    HapticFeedback.selectionClick();
    var nextOffset = _cycleIndex[source] ?? 0;
    if (nextOffset == 0 && isToday) {
      final upcomingIdx = candidates.indexWhere(
        (e) =>
            (source == TimelineEntrySource.task && !e.isCompleted) ||
            (source != TimelineEntrySource.task && e.endTime.isAfter(now)),
      );
      if (upcomingIdx >= 0) {
        nextOffset = upcomingIdx;
      }
    }

    final targetIndex = nextOffset % candidates.length;
    final target = candidates[targetIndex];
    _cycleIndex[source] = (targetIndex + 1) % candidates.length;

    final id = keyIdBuilder(target);
    _scrollToKey(_keyFor(id), highlightId: id);
  }

  Future<void> _handleClearDay(DateTime day) async {
    HapticFeedback.mediumImpact();
    await widget.controller.clearDay(day);
  }

  Future<void> _handleClearWeek(DateTime day) async {
    HapticFeedback.mediumImpact();
    await widget.controller.clearWeek(day);
  }

  Future<void> _handleRestore() async {
    HapticFeedback.lightImpact();
    await widget.controller.restoreLastCleared();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final l10n = context.l10n;
        final selected = widget.controller.selectedDate;
        if (_lastDate == null ||
            !ScheduleEngine.isSameDay(_lastDate!, selected)) {
          _lastDate = selected;
          _cycleIndex.clear();
        }

        final now = DateTime.now();
        final isToday = ScheduleEngine.isSameDay(selected, now);
        final allEntries = widget.controller.entriesForDate(selected);
        // Every entry with a specific time (events, bookings, weekly/monthly
        // routines, timed memos, and timed tasks) appears chronologically on Today's timeline.
        final timelineEntries = allEntries
            .where((e) => !e.isAllDay || e.source == TimelineEntrySource.event)
            .toList();
        final eventEntries = timelineEntries
            .where((e) => e.source == TimelineEntrySource.event)
            .toList();
        final bookingEntries = timelineEntries
            .where((e) => e.source == TimelineEntrySource.booking)
            .toList();
        final memoEntries = allEntries
            .where((e) => e.source == TimelineEntrySource.memo)
            .toList();
        final taskEntries = allEntries
            .where((e) => e.source == TimelineEntrySource.task)
            .toList();
        final untimedTaskEntries = taskEntries
            .where((e) => e.isAllDay)
            .toList();
        final summary = widget.controller.summarizeDay(selected);
        final backup = widget.controller.lastClearBackup;

        final navTitle = isToday
            ? l10n.tabToday
            : HazelDateFormat.navDayTitle(context, selected);

        return CupertinoPageScaffold(
          backgroundColor: HazelTheme.groupedBg(context),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                transitionBetweenRoutes: false,
                largeTitle: Text(navTitle),
                leading: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => showSettingsSheet(
                    context,
                    controller: widget.controller,
                  ),
                  child: const Icon(CupertinoIcons.gear, size: 22),
                ),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => showCreateEntrySheet(
                    context,
                    controller: widget.controller,
                    initialDate: selected,
                  ),
                  child: const Icon(CupertinoIcons.plus, size: 24),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CalendarFilterBar(controller: widget.controller),
                      const SizedBox(height: 10),
                      RepaintBoundary(
                        child: WeekStrip(
                          controller: widget.controller,
                          selectedDate: selected,
                          onSelectDate: widget.controller.selectDate,
                          onClearDay: () => _handleClearDay(selected),
                          onClearWeek: () => _handleClearWeek(selected),
                          canRestore: widget.controller.canRestoreCleared,
                          onRestore: _handleRestore,
                        ),
                      ),
                      if (backup != null) ...[
                        const SizedBox(height: 10),
                        _RestoreBanner(
                          backup: backup,
                          onRestore: _handleRestore,
                          onDismiss: () {
                            HapticFeedback.selectionClick();
                            widget.controller.dismissRestoreBackup();
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                      _DailyPulseBar(
                        summary: summary,
                        onTapEvents: () => _jumpToSource(
                          source: TimelineEntrySource.event,
                          candidates: eventEntries,
                          isToday: isToday,
                          now: now,
                          keyIdBuilder: (e) =>
                              'timeline:${e.source.name}:${e.sourceId}',
                        ),
                        onTapMemos: () => _jumpToSource(
                          source: TimelineEntrySource.memo,
                          candidates: memoEntries,
                          isToday: isToday,
                          now: now,
                          keyIdBuilder: (e) => e.isAllDay
                              ? 'memo:${e.sourceId}'
                              : 'timeline:${e.source.name}:${e.sourceId}',
                        ),
                        onTapBookings: () => _jumpToSource(
                          source: TimelineEntrySource.booking,
                          candidates: bookingEntries,
                          isToday: isToday,
                          now: now,
                          keyIdBuilder: (e) =>
                              'timeline:${e.source.name}:${e.sourceId}',
                        ),
                        onTapTasks: () => _jumpToSource(
                          source: TimelineEntrySource.task,
                          candidates: taskEntries,
                          isToday: isToday,
                          now: now,
                          keyIdBuilder: (e) => e.isAllDay
                              ? 'task:${e.sourceId}'
                              : 'timeline:${e.source.name}:${e.sourceId}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _QuickAddStrip(
                        onPickMode: (mode) => showCreateEntrySheet(
                          context,
                          controller: widget.controller,
                          initialDate: selected,
                          initialMode: mode,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.sectionMemos,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 24),
                              onPressed: () => showCreateEntrySheet(
                                context,
                                controller: widget.controller,
                                initialDate: selected,
                                initialMode: CreateEntryMode.memo,
                              ),
                              child: Text(
                                l10n.addMemoButton,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (memoEntries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: HazelTheme.cardDecoration(
                              context,
                              radius: 14,
                            ),
                            child: Text(
                              l10n.todayNoMemos(
                                HazelDateFormat.shortMonthDay(
                                  context,
                                  selected,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 13.5,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: memoEntries.map((entry) {
                              final memoKeyId = 'memo:${entry.sourceId}';
                              return _MemoCard(
                                key: _keyFor(memoKeyId),
                                entry: entry,
                                calendar: widget.controller.calendarById(
                                  entry.calendarId,
                                ),
                                isHighlighted: _highlightedKey == memoKeyId,
                                onTap: () => showEntryDetailSheet(
                                  context,
                                  controller: widget.controller,
                                  entry: entry,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.sectionTimeline,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                HazelDateFormat.fullDayHeading(
                                  context,
                                  selected,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: HazelTheme.secondaryLabel(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (timelineEntries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: EmptyStateCard(
                            icon: CupertinoIcons.sun_max,
                            title: l10n.todayClearTitle,
                            subtitle: l10n.todayClearSubtitle,
                            actionLabel: widget.controller.canRestoreCleared
                                ? l10n.restoreButton
                                : l10n.todayAddToTimeline,
                            onAction: widget.controller.canRestoreCleared
                                ? _handleRestore
                                : () => showCreateEntrySheet(
                                    context,
                                    controller: widget.controller,
                                    initialDate: selected,
                                  ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildTimelineWithNowLine(
                            context,
                            entries: timelineEntries,
                            isToday: isToday,
                            now: now,
                          ),
                        ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.sectionTasksAndReminders,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 24),
                              onPressed: () => showCreateEntrySheet(
                                context,
                                controller: widget.controller,
                                initialDate: selected,
                                initialMode: CreateEntryMode.task,
                              ),
                              child: Text(
                                l10n.addTaskButton,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (untimedTaskEntries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: HazelTheme.cardDecoration(
                              context,
                              radius: 14,
                            ),
                            child: Text(
                              taskEntries.isNotEmpty
                                  ? l10n.todayTimedTasksNote
                                  : l10n.todayNoTasks(
                                      HazelDateFormat.shortMonthDay(
                                        context,
                                        selected,
                                      ),
                                    ),
                              style: TextStyle(
                                fontSize: 14,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: untimedTaskEntries.map((entry) {
                              final taskKeyId = 'task:${entry.sourceId}';
                              return TimelineCard(
                                key: _keyFor(taskKeyId),
                                entry: entry,
                                calendar: widget.controller.calendarById(
                                  entry.calendarId,
                                ),
                                isHighlighted: _highlightedKey == taskKeyId,
                                onTap: () => showEntryDetailSheet(
                                  context,
                                  controller: widget.controller,
                                  entry: entry,
                                ),
                                onToggleComplete: () => _toggleEntry(entry),
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineWithNowLine(
    BuildContext context, {
    required List<TimelineEntry> entries,
    required bool isToday,
    required DateTime now,
  }) {
    final children = <Widget>[];
    var insertedNow = false;

    for (final entry in entries) {
      if (isToday &&
          !insertedNow &&
          !entry.isAllDay &&
          entry.startTime.isAfter(now)) {
        children.add(_NowIndicator(now: now));
        insertedNow = true;
      }
      final keyId = 'timeline:${entry.source.name}:${entry.sourceId}';
      children.add(
        TimelineCard(
          key: _keyFor(keyId),
          entry: entry,
          calendar: widget.controller.calendarById(entry.calendarId),
          isHighlighted: _highlightedKey == keyId,
          onTap: () => showEntryDetailSheet(
            context,
            controller: widget.controller,
            entry: entry,
          ),
          onToggleComplete: entry.canToggleComplete
              ? () => _toggleEntry(entry)
              : null,
        ),
      );
    }

    if (isToday && !insertedNow) {
      children.add(_NowIndicator(now: now));
    }

    return Column(children: children);
  }

  void _toggleEntry(TimelineEntry entry) {
    if (entry.scheduleItem != null) {
      widget.controller.toggleItemCompletion(
        entry.scheduleItem!.id,
        entry.dateKey,
      );
    } else if (entry.routine != null) {
      widget.controller.toggleRoutineCompletion(
        entry.routine!.id,
        entry.dateKey,
      );
    }
  }
}

class _RestoreBanner extends StatelessWidget {
  const _RestoreBanner({
    required this.backup,
    required this.onRestore,
    required this.onDismiss,
  });

  final ScheduleBackup backup;
  final VoidCallback onRestore;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = HazelTheme.primary(context);
    final dateText = HazelDateFormat.shortMonthDay(context, backup.targetDate);
    final label = switch (backup.scope) {
      ClearBackupScope.day => l10n.clearedDayBanner(dateText),
      ClearBackupScope.week => l10n.clearedWeekBanner(dateText),
      ClearBackupScope.all => l10n.clearedAllBanner,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: HazelTheme.cardDecoration(
        context,
        radius: 14,
        borderColor: accent.withValues(alpha: 0.45),
        borderWidth: 1,
      ),
      child: Row(
        children: [
          Icon(CupertinoIcons.arrow_uturn_left_circle, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: HazelTheme.label(context),
              ),
            ),
          ),
          const SizedBox(width: 6),
          CupertinoButton.filled(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            minimumSize: const Size(0, 28),
            borderRadius: BorderRadius.circular(14),
            onPressed: onRestore,
            child: Text(
              l10n.restoreButton,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(4),
            minimumSize: const Size(26, 26),
            onPressed: onDismiss,
            child: Icon(
              CupertinoIcons.xmark,
              size: 14,
              color: HazelTheme.tertiaryLabel(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyPulseBar extends StatelessWidget {
  const _DailyPulseBar({
    required this.summary,
    required this.onTapEvents,
    required this.onTapMemos,
    required this.onTapBookings,
    required this.onTapTasks,
  });

  final DaySummary summary;
  final VoidCallback onTapEvents;
  final VoidCallback onTapMemos;
  final VoidCallback onTapBookings;
  final VoidCallback onTapTasks;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = HazelTheme.primary(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatTile(
              icon: CupertinoIcons.calendar,
              iconColor: accent,
              value: '${summary.eventsCount}',
              label: l10n.statEvents,
              onTap: onTapEvents,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatTile(
              icon: CupertinoIcons.doc_text,
              iconColor: accent,
              value: '${summary.memosCount}',
              label: l10n.statMemo,
              onTap: onTapMemos,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatTile(
              icon: CupertinoIcons.person_2_fill,
              iconColor: accent,
              value: '${summary.activeBookingsCount}',
              label: l10n.statBookings,
              onTap: onTapBookings,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatTile(
              icon: CupertinoIcons.checkmark_circle_fill,
              iconColor: accent,
              value: '${summary.tasksCompleted}/${summary.tasksTotal}',
              label: l10n.statTasks,
              onTap: onTapTasks,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
        decoration: HazelTheme.cardDecoration(context, radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 13.5, color: iconColor),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: HazelTheme.label(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: HazelTheme.secondaryLabel(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAddStrip extends StatelessWidget {
  const _QuickAddStrip({required this.onPickMode});

  final ValueChanged<CreateEntryMode> onPickMode;

  @override
  Widget build(BuildContext context) {
    final accent = HazelTheme.primary(context);
    final actions = <(CreateEntryMode, IconData)>[
      (CreateEntryMode.event, CupertinoIcons.calendar_badge_plus),
      (CreateEntryMode.memo, CupertinoIcons.doc_text),
      (CreateEntryMode.booking, CupertinoIcons.person_badge_plus),
      (CreateEntryMode.task, CupertinoIcons.checkmark_circle),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onPickMode(actions[i].$1);
                },
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: HazelTheme.cardDecoration(
                    context,
                    radius: 18,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(actions[i].$2, size: 14, color: accent),
                        const SizedBox(width: 4),
                        Text(
                          '+ ${actions[i].$1.localizedLabel(context)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: HazelTheme.label(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NowIndicator extends StatelessWidget {
  const _NowIndicator({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final accent = HazelTheme.primary(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Text(
              HazelDateFormat.time(context, now),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              color: accent.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoCard extends StatelessWidget {
  const _MemoCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.calendar,
    this.isHighlighted = false,
  });

  final TimelineEntry entry;
  final VoidCallback onTap;
  final ScheduleCalendar? calendar;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final accent = entry.colorTag.color;
    final notes = entry.scheduleItem?.notes ?? '';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: HazelTheme.cardDecoration(
          context,
          radius: 14,
          borderColor: isHighlighted ? HazelTheme.primary(context) : null,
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
              child: ColoredBox(color: accent),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16.5, 11, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              CupertinoIcons.doc_text,
                              size: 14,
                              color: accent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: HazelTheme.label(context),
                                ),
                              ),
                            ),
                            if (calendar != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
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
                                      constraints: const BoxConstraints(
                                        maxWidth: 64,
                                      ),
                                      child: Text(
                                        calendar!.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: HazelTheme.secondaryLabel(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (!entry.isAllDay) ...[
                              const SizedBox(width: 6),
                              Text(
                                HazelDateFormat.time(
                                  context,
                                  entry.startTime,
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: HazelTheme.secondaryLabel(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (notes.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            notes,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: HazelTheme.secondaryLabel(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    CupertinoIcons.chevron_forward,
                    size: 16,
                    color: HazelTheme.tertiaryLabel(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
