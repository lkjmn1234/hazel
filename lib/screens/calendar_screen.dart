import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import '../widgets/calendar_filter_bar.dart';
import '../widgets/calendars_sheet.dart';
import '../widgets/create_entry_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_detail_sheet.dart';
import '../widgets/timeline_card.dart';

enum _CalendarViewMode { month, agenda }

enum _AgendaFilter {
  all,
  events,
  bookings,
  memos,
  tasks;

  String localizedLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      _AgendaFilter.all => l10n.filterAll,
      _AgendaFilter.events => l10n.filterEvents,
      _AgendaFilter.bookings => l10n.filterBookings,
      _AgendaFilter.memos => l10n.filterMemos,
      _AgendaFilter.tasks => l10n.filterTasks,
    };
  }
}

/// Interactive iOS Month Grid & Upcoming Agenda calendar screen.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  _CalendarViewMode _viewMode = _CalendarViewMode.month;
  _AgendaFilter _filter = _AgendaFilter.all;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final initial = widget.controller.selectedDate;
    _visibleMonth = DateTime(initial.year, initial.month, 1);
  }

  void _shiftMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  bool _matchesFilter(TimelineEntry entry) {
    return switch (_filter) {
      _AgendaFilter.all => true,
      _AgendaFilter.events => entry.source == TimelineEntrySource.event,
      _AgendaFilter.bookings => entry.source == TimelineEntrySource.booking,
      _AgendaFilter.memos => entry.source == TimelineEntrySource.memo,
      _AgendaFilter.tasks => entry.source == TimelineEntrySource.task,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final l10n = context.l10n;
        final selected = widget.controller.selectedDate;
        return CupertinoPageScaffold(
          backgroundColor: HazelTheme.groupedBg(context),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                transitionBetweenRoutes: false,
                largeTitle: Text(l10n.tabCalendar),
                leading: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => showCalendarsSheet(
                    context,
                    controller: widget.controller,
                  ),
                  child: const Icon(
                    CupertinoIcons.slider_horizontal_3,
                    size: 22,
                  ),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: SizedBox(
                        width: double.infinity,
                        child:
                            CupertinoSlidingSegmentedControl<_CalendarViewMode>(
                          groupValue: _viewMode,
                          onValueChanged: (mode) {
                            if (mode != null) {
                              HapticFeedback.selectionClick();
                              setState(() => _viewMode = mode);
                            }
                          },
                          children: {
                            _CalendarViewMode.month: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                l10n.calendarMonth,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            _CalendarViewMode.agenda: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                l10n.calendarAgenda,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          },
                        ),
                      ),
                    ),
                    CalendarFilterBar(controller: widget.controller),
                    const SizedBox(height: 10),
                    if (_viewMode == _CalendarViewMode.month)
                      _buildMonthView(context, selected)
                    else
                      _buildAgendaView(context),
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

  Widget _buildMonthView(BuildContext context, DateTime selected) {
    final l10n = context.l10n;
    final today = ScheduleEngine.dateOnly(DateTime.now());
    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final leadingBlanks = firstOfMonth.weekday - DateTime.monday;
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    final selectedEntries = widget.controller.entriesForDate(selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RepaintBoundary(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: HazelTheme.cardDecoration(context),
          child: Column(
            children: [
              Row(
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.all(6),
                    minimumSize: const Size(32, 32),
                    onPressed: () => _shiftMonth(-1),
                    child: Icon(
                      CupertinoIcons.chevron_left,
                      size: 18,
                      color: HazelTheme.secondaryLabel(context),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      HazelDateFormat.monthYear(context, _visibleMonth),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: HazelTheme.label(context),
                      ),
                    ),
                  ),
                  if (_visibleMonth.year != today.year ||
                      _visibleMonth.month != today.month)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        minimumSize: const Size(0, 26),
                        color: HazelTheme.primary(
                          context,
                        ).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _visibleMonth = DateTime(today.year, today.month);
                          });
                          widget.controller.selectDate(today);
                        },
                        child: Text(
                          l10n.labelToday,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: HazelTheme.primary(context),
                          ),
                        ),
                      ),
                    ),
                  CupertinoButton(
                    padding: const EdgeInsets.all(6),
                    minimumSize: const Size(32, 32),
                    onPressed: () => _shiftMonth(1),
                    child: Icon(
                      CupertinoIcons.chevron_right,
                      size: 18,
                      color: HazelTheme.secondaryLabel(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: HazelDateFormat.weekdayInitials(context)
                    .map(
                      (label) => Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: HazelTheme.secondaryLabel(context),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 6),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalCells,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisExtent: 46,
                ),
                itemBuilder: (context, index) {
                  final dayNumber = index - leadingBlanks + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const SizedBox.shrink();
                  }
                  final day = DateTime(
                    _visibleMonth.year,
                    _visibleMonth.month,
                    dayNumber,
                  );
                  final isSelected = ScheduleEngine.isSameDay(day, selected);
                  final isToday = ScheduleEngine.isSameDay(day, today);
                  final entries = widget.controller.entriesForDate(day);
                  final dots = entries
                      .map((e) => e.colorTag.color)
                      .toSet()
                      .take(3)
                      .toList();

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.controller.selectDate(day);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? HazelTheme.primary(context)
                                : (isToday
                                      ? HazelTheme.primary(
                                          context,
                                        ).withValues(alpha: 0.12)
                                      : CupertinoColors.transparent),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$dayNumber',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: isSelected || isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? CupertinoColors.white
                                  : (isToday
                                        ? HazelTheme.primary(context)
                                        : HazelTheme.label(context)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          height: 5,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dots
                                .map(
                                  (color) => Container(
                                    width: 4.5,
                                    height: 4.5,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  HazelDateFormat.fullDayHeading(context, selected),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: HazelTheme.label(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.itemCount(selectedEntries.length),
                style: TextStyle(
                  fontSize: 13,
                  color: HazelTheme.secondaryLabel(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (selectedEntries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: EmptyStateCard(
              icon: CupertinoIcons.calendar,
              title: l10n.calendarEmptyTitle,
              subtitle: l10n.calendarEmptySubtitle,
              actionLabel: l10n.calendarScheduleAction,
              onAction: () => showCreateEntrySheet(
                context,
                controller: widget.controller,
                initialDate: selected,
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: selectedEntries
                  .map(
                    (entry) => TimelineCard(
                      entry: entry,
                      calendar: widget.controller.calendarById(
                        entry.calendarId,
                      ),
                      onTap: () => showEntryDetailSheet(
                        context,
                        controller: widget.controller,
                        entry: entry,
                      ),
                      onToggleComplete: entry.canToggleComplete
                          ? () => _toggleEntry(entry)
                          : null,
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildAgendaView(BuildContext context) {
    final l10n = context.l10n;
    final today = ScheduleEngine.dateOnly(DateTime.now());
    final upcomingDays = List<DateTime>.generate(
      14,
      (i) => today.add(Duration(days: i)),
    );
    final grouped = <(DateTime, List<TimelineEntry>)>[];

    for (final day in upcomingDays) {
      final matching = widget.controller
          .entriesForDate(day)
          .where(_matchesFilter)
          .toList();
      if (matching.isNotEmpty) {
        grouped.add((day, matching));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _AgendaFilter.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = _AgendaFilter.values[index];
              final selected = filter == _filter;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _filter = filter);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: selected
                      ? BoxDecoration(
                          color: HazelTheme.primary(context),
                          borderRadius: BorderRadius.circular(17),
                        )
                      : HazelTheme.cardDecoration(context, radius: 17),
                  child: Text(
                    filter.localizedLabel(context),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? CupertinoColors.white
                          : HazelTheme.label(context),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        if (grouped.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: EmptyStateCard(
              icon: CupertinoIcons.list_bullet,
              title: l10n.agendaEmptyTitle(_filter.localizedLabel(context)),
              subtitle: l10n.agendaEmptySubtitle,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: grouped.map((pair) {
                final (day, entries) = pair;
                final isToday = ScheduleEngine.isSameDay(day, today);
                final isTomorrow = ScheduleEngine.isSameDay(
                  day,
                  today.add(const Duration(days: 1)),
                );
                final shortDate = HazelDateFormat.shortMonthDay(context, day);
                final heading = isToday
                    ? '${l10n.labelToday.toUpperCase()} · ${shortDate.toUpperCase()}'
                    : isTomorrow
                    ? '${l10n.labelTomorrow.toUpperCase()} · ${shortDate.toUpperCase()}'
                    : HazelDateFormat.fullDayHeading(context, day).toUpperCase();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 6),
                        child: Text(
                          heading,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: isToday
                                ? HazelTheme.primary(context)
                                : HazelTheme.secondaryLabel(context),
                          ),
                        ),
                      ),
                      ...entries.map(
                        (entry) => TimelineCard(
                          entry: entry,
                          calendar: widget.controller.calendarById(
                            entry.calendarId,
                          ),
                          onTap: () => showEntryDetailSheet(
                            context,
                            controller: widget.controller,
                            entry: entry,
                          ),
                          onToggleComplete: entry.canToggleComplete
                              ? () => _toggleEntry(entry)
                              : null,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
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
