import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/routine.dart';
import '../models/schedule_calendar.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/hazel_modal_route.dart';

/// Recurring Time-Blocking & Routines manager supporting both weekly
/// (Mon–Sun) and monthly (calendar days 1–31) schedules.
class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  Future<void> _showRoutineEditor(
    BuildContext context, {
    RoutineBlock? existing,
  }) async {
    final l10n = context.l10n;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var category = existing?.category ?? 'Memo';
    var startMinute = existing?.startMinute ?? 9 * 60;
    var durationMinutes = existing?.durationMinutes ?? 60;
    var frequency = existing?.frequency ?? RoutineFrequency.weekly;
    var weekdays = List<int>.from(existing?.weekdays ?? [1, 2, 3, 4, 5]);
    var monthDays = List<int>.from(
      existing?.monthDays ?? [DateTime.now().day],
    );
    var colorTag = existing?.colorTag ?? HazelColorTag.indigo;
    var calendarId = existing?.calendarId ?? controller.defaultCalendarId;
    var blocksBookings = existing?.blocksBookings ?? true;

    const categories = ['Memo', 'Routine', 'Wellness', 'Admin'];
    const dayNumbers = [1, 2, 3, 4, 5, 6, 7];

    await Navigator.of(context, rootNavigator: true).push<void>(
      hazelModalRoute<void>(
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setModalState) => CupertinoPageScaffold(
            backgroundColor: HazelTheme.groupedBg(sheetContext),
            navigationBar: CupertinoNavigationBar(
              transitionBetweenRoutes: false,
              backgroundColor: HazelTheme.barBg(sheetContext),
              leading: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(l10n.actionCancel),
              ),
              middle: Text(
                existing == null
                    ? l10n.routineNewTitle
                    : l10n.routineEditTitle,
              ),
              trailing: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  final title = titleCtrl.text.trim();
                  final validDays = frequency == RoutineFrequency.weekly
                      ? weekdays.isNotEmpty
                      : monthDays.isNotEmpty;
                  if (title.isEmpty || !validDays) return;
                  await controller.saveRoutine(
                    RoutineBlock(
                      id: existing?.id ?? '',
                      title: title,
                      startMinute: startMinute,
                      durationMinutes: durationMinutes,
                      frequency: frequency,
                      weekdays: weekdays..sort(),
                      monthDays: monthDays..sort(),
                      category: category,
                      notes: notesCtrl.text.trim(),
                      colorTag: colorTag,
                      calendarId: calendarId,
                      isEnabled: existing?.isEnabled ?? true,
                      blocksBookings: blocksBookings,
                      completedDateKeys:
                          existing?.completedDateKeys ?? const <String>[],
                      excludedDateKeys:
                          existing?.excludedDateKeys ?? const <String>[],
                    ),
                  );
                  HapticFeedback.lightImpact();
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                },
                child: Text(
                  l10n.actionSave,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  CupertinoListSection.insetGrouped(
                    backgroundColor: HazelTheme.groupedBg(sheetContext),
                    decoration: HazelTheme.sectionDecoration(sheetContext),
                    header: Text(l10n.routineDetailsHeader),
                    children: [
                      CupertinoTextFormFieldRow(
                        controller: titleCtrl,
                        placeholder: l10n.placeholderRoutineTitle,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: CupertinoSlidingSegmentedControl<String>(
                          groupValue: category,
                          onValueChanged: (val) {
                            if (val != null) {
                              setModalState(() => category = val);
                            }
                          },
                          children: {
                            for (final cat in categories)
                              cat: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 5,
                                ),
                                child: Text(
                                  l10n.routineCategoryLabel(cat),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          },
                        ),
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    backgroundColor: HazelTheme.groupedBg(sheetContext),
                    decoration: HazelTheme.sectionDecoration(sheetContext),
                    header: Text(l10n.routineScheduleHeader),
                    children: [
                      CupertinoListTile(
                        title: Text(l10n.routineStartsAt),
                        additionalInfo: Text(
                          HazelDateFormat.minutesOfDay(
                            sheetContext,
                            startMinute,
                          ),
                        ),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () {
                          var temp = DateTime(
                            2026,
                            1,
                            1,
                            startMinute ~/ 60,
                            startMinute % 60,
                          );
                          showCupertinoModalPopup<void>(
                            context: sheetContext,
                            builder: (popupContext) => Container(
                              height: 260,
                              color: HazelTheme.cardBg(popupContext),
                              child: SafeArea(
                                top: false,
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        CupertinoButton(
                                          onPressed: () =>
                                              Navigator.of(popupContext).pop(),
                                          child: Text(l10n.actionCancel),
                                        ),
                                        CupertinoButton(
                                          onPressed: () {
                                            setModalState(() {
                                              startMinute =
                                                  temp.hour * 60 + temp.minute;
                                            });
                                            Navigator.of(popupContext).pop();
                                          },
                                          child: Text(
                                            l10n.actionDone,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Expanded(
                                      child: CupertinoDatePicker(
                                        mode: CupertinoDatePickerMode.time,
                                        minuteInterval: 5,
                                        initialDateTime: temp,
                                        onDateTimeChanged: (val) => temp = val,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: CupertinoSlidingSegmentedControl<int>(
                          groupValue: durationMinutes,
                          onValueChanged: (val) {
                            if (val != null) {
                              setModalState(() => durationMinutes = val);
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
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                        child: SizedBox(
                          width: double.infinity,
                          child:
                              CupertinoSlidingSegmentedControl<
                                RoutineFrequency
                              >(
                                groupValue: frequency,
                                onValueChanged: (val) {
                                  if (val != null) {
                                    HapticFeedback.selectionClick();
                                    setModalState(() => frequency = val);
                                  }
                                },
                                children: {
                                  RoutineFrequency.weekly: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    child: Text(
                                      l10n.routineFrequencyWeekly,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  RoutineFrequency.monthly: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    child: Text(
                                      l10n.routineFrequencyMonthly,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                },
                              ),
                        ),
                      ),
                      if (frequency == RoutineFrequency.weekly)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: dayNumbers.map((dayNum) {
                              final active = weekdays.contains(dayNum);
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setModalState(() {
                                    if (active && weekdays.length > 1) {
                                      weekdays.remove(dayNum);
                                    } else if (!active) {
                                      weekdays.add(dayNum);
                                    }
                                  });
                                },
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? colorTag.color
                                        : HazelTheme.tertiaryBg(sheetContext),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    HazelDateFormat.weekdayInitial(
                                      sheetContext,
                                      dayNum,
                                    ),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? CupertinoColors.white
                                          : HazelTheme.secondaryLabel(
                                              sheetContext,
                                            ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: 31,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7,
                                      mainAxisSpacing: 6,
                                      crossAxisSpacing: 6,
                                      childAspectRatio: 1.0,
                                    ),
                                itemBuilder: (ctx, idx) {
                                  final day = idx + 1;
                                  final active = monthDays.contains(day);
                                  return GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setModalState(() {
                                        if (active && monthDays.length > 1) {
                                          monthDays.remove(day);
                                        } else if (!active) {
                                          monthDays.add(day);
                                          monthDays.sort();
                                        }
                                      });
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? colorTag.color
                                            : HazelTheme.tertiaryBg(ctx),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '$day',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: active
                                              ? CupertinoColors.white
                                              : HazelTheme.label(ctx),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.routineMonthlySelected(
                                  (List<int>.from(monthDays)..sort()).join(
                                    sheetContext.isZh ? '、' : ', ',
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: HazelTheme.secondaryLabel(
                                    sheetContext,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    backgroundColor: HazelTheme.groupedBg(sheetContext),
                    decoration: HazelTheme.sectionDecoration(sheetContext),
                    header: Text(l10n.routineProtectionHeader),
                    children: [
                      CupertinoListTile(
                        title: Text(l10n.routineProtectTitle),
                        subtitle: Text(l10n.routineProtectSubtitle),
                        trailing: CupertinoSwitch(
                          activeTrackColor: HazelTheme.primary(sheetContext),
                          value: blocksBookings,
                          onChanged: (val) =>
                              setModalState(() => blocksBookings = val),
                        ),
                      ),
                      Builder(
                        builder: (tileContext) {
                          final cal = controller.calendarById(calendarId);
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
                                  constraints: const BoxConstraints(
                                    maxWidth: 140,
                                  ),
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
                            onTap: () => showCupertinoModalPopup<void>(
                              context: tileContext,
                              builder: (popupContext) => CupertinoActionSheet(
                                title: Text(l10n.entryCalendarLabel),
                                actions: controller.calendars
                                    .map(
                                      (option) => CupertinoActionSheetAction(
                                        onPressed: () {
                                          setModalState(() {
                                            calendarId = option.id;
                                            if (existing == null) {
                                              colorTag = option.colorTag;
                                            }
                                          });
                                          Navigator.of(popupContext).pop();
                                        },
                                        child: Text(option.name),
                                      ),
                                    )
                                    .toList(),
                                cancelButton: CupertinoActionSheetAction(
                                  isDefaultAction: true,
                                  onPressed: () =>
                                      Navigator.of(popupContext).pop(),
                                  child: Text(l10n.actionCancel),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: HazelColorTag.values.map((tag) {
                            final selected = tag == colorTag;
                            return GestureDetector(
                              onTap: () => setModalState(() => colorTag = tag),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: tag.color,
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(
                                          color: HazelTheme.label(sheetContext),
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
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    backgroundColor: HazelTheme.groupedBg(sheetContext),
                    decoration: HazelTheme.sectionDecoration(sheetContext),
                    header: Text(l10n.routineNotesHeader),
                    children: [
                      CupertinoTextFormFieldRow(
                        controller: notesCtrl,
                        placeholder: l10n.placeholderRoutineNotes,
                        maxLines: 2,
                      ),
                    ],
                  ),
                  if (existing != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: CupertinoButton(
                        color: CupertinoColors.systemRed
                            .resolveFrom(sheetContext)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        onPressed: () async {
                          await controller.deleteRoutine(existing.id);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                        child: Text(
                          l10n.routineDeleteButton,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: CupertinoColors.systemRed.resolveFrom(
                              sheetContext,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final l10n = context.l10n;
        final routines = controller.routines;
        final enabledRoutines = routines.where((r) => r.isEnabled).toList();
        final weeklyMinutes = enabledRoutines.fold<int>(0, (sum, r) {
          if (r.frequency == RoutineFrequency.weekly) {
            return sum + (r.durationMinutes * r.weekdays.length);
          }
          return sum + ((r.durationMinutes * r.monthDays.length) ~/ 4);
        });
        final protectedCount = enabledRoutines
            .where((r) => r.blocksBookings)
            .length;
        final todayKey = ScheduleEngine.dateKey(DateTime.now());

        return CupertinoPageScaffold(
          backgroundColor: HazelTheme.groupedBg(context),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                transitionBetweenRoutes: false,
                largeTitle: Text(l10n.tabRoutines),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _showRoutineEditor(context),
                  child: const Icon(CupertinoIcons.plus, size: 24),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: HazelTheme.cardDecoration(context),
                        child: Row(
                          children: [
                            Expanded(
                              child: _FocusMetric(
                                value: weeklyMinutes == 0
                                    ? (context.isZh ? '0小時' : '0h')
                                    : HazelDateFormat.durationCompact(
                                        context,
                                        weeklyMinutes,
                                      ),
                                label: l10n.routinesWeeklyBlocks,
                                color: HazelTheme.label(context),
                              ),
                            ),
                            Container(
                              width: 0.7,
                              height: 36,
                              color: HazelTheme.separator(context),
                            ),
                            Expanded(
                              child: _FocusMetric(
                                value: '${enabledRoutines.length}',
                                label: l10n.routinesActive,
                                color: HazelTheme.label(context),
                              ),
                            ),
                            Container(
                              width: 0.7,
                              height: 36,
                              color: HazelTheme.separator(context),
                            ),
                            Expanded(
                              child: _FocusMetric(
                                value: '$protectedCount',
                                label: l10n.routinesShielded,
                                color: HazelTheme.primary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          l10n.routinesSectionHeader,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: HazelTheme.secondaryLabel(context),
                          ),
                        ),
                      ),
                      if (routines.isEmpty)
                        EmptyStateCard(
                          icon: CupertinoIcons.timer,
                          title: l10n.routinesEmptyTitle,
                          subtitle: l10n.routinesEmptySubtitle,
                          actionLabel: l10n.routinesCreateButton,
                          onAction: () => _showRoutineEditor(context),
                        )
                      else
                        ...routines.map((routine) {
                          final streak = controller.routineStreak(routine);
                          final doneToday = routine.isCompletedOn(todayKey);
                          return _RoutineCard(
                            routine: routine,
                            calendar: controller.calendarById(
                              routine.calendarId,
                            ),
                            streak: streak,
                            doneToday: doneToday,
                            onTap: () =>
                                _showRoutineEditor(context, existing: routine),
                            onToggleEnabled: (enabled) => controller
                                .toggleRoutineEnabled(routine.id, enabled),
                            onToggleTodayDone: () {
                              HapticFeedback.selectionClick();
                              controller.toggleRoutineCompletion(
                                routine.id,
                                todayKey,
                              );
                            },
                          );
                        }),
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
}

class _FocusMetric extends StatelessWidget {
  const _FocusMetric({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            color: HazelTheme.secondaryLabel(context),
          ),
        ),
      ],
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.streak,
    required this.doneToday,
    required this.onTap,
    required this.onToggleEnabled,
    required this.onToggleTodayDone,
    this.calendar,
  });

  final RoutineBlock routine;
  final ScheduleCalendar? calendar;
  final int streak;
  final bool doneToday;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleEnabled;
  final VoidCallback onToggleTodayDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = routine.colorTag.color;
    final weekdayShorts = HazelDateFormat.weekdayInitials(context);

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: routine.isEnabled ? 1.0 : 0.55,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: HazelTheme.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      routine.frequency == RoutineFrequency.monthly
                          ? CupertinoIcons.calendar
                          : CupertinoIcons.timer,
                      size: 19,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          routine.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: HazelTheme.label(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${HazelDateFormat.minutesOfDay(context, routine.startMinute)} – ${HazelDateFormat.minutesOfDay(context, routine.endMinute)} · ${HazelDateFormat.durationCompact(context, routine.durationMinutes)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: HazelTheme.secondaryLabel(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  CupertinoSwitch(
                    activeTrackColor: HazelTheme.primary(context),
                    value: routine.isEnabled,
                    onChanged: onToggleEnabled,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: routine.frequency == RoutineFrequency.weekly
                        ? Row(
                            children: List<Widget>.generate(7, (index) {
                              final active = routine.weekdays.contains(
                                index + 1,
                              );
                              return Container(
                                width: 22,
                                height: 22,
                                margin: const EdgeInsets.only(right: 4),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? accent.withValues(alpha: 0.18)
                                      : HazelTheme.tertiaryBg(context),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  weekdayShorts[index],
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? accent
                                        : HazelTheme.tertiaryLabel(context),
                                  ),
                                ),
                              );
                            }),
                          )
                        : _MonthlyDaysChips(
                            prefix: l10n.routineMonthlyPrefix,
                            days: routine.monthDays,
                            accent: accent,
                          ),
                  ),
                  if (streak > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: HazelTheme.primary(context).withValues(
                          alpha: 0.14,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.flame_fill,
                            size: 13,
                            color: HazelTheme.primary(context),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            context.isZh
                                ? '$streak${routine.frequency == RoutineFrequency.monthly ? '次' : '天'}'
                                : '$streak${routine.frequency == RoutineFrequency.monthly ? 'x' : 'd'}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: HazelTheme.primary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (calendar != null)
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
                                Text(
                                  calendar!.name,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: HazelTheme.secondaryLabel(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (routine.blocksBookings)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CupertinoIcons.lock_shield_fill,
                                size: 14,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.routinesShieldsBookings,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: HazelTheme.secondaryLabel(context),
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            l10n.routineCategoryLabel(routine.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: HazelTheme.secondaryLabel(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    minimumSize: const Size(0, 28),
                    color: doneToday
                        ? HazelTheme.primary(context).withValues(alpha: 0.16)
                        : HazelTheme.tertiaryBg(context),
                    borderRadius: BorderRadius.circular(14),
                    onPressed: onToggleTodayDone,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          doneToday
                              ? CupertinoIcons.checkmark_circle_fill
                              : CupertinoIcons.circle,
                          size: 14,
                          color: doneToday
                              ? HazelTheme.primary(context)
                              : HazelTheme.secondaryLabel(context),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          doneToday ? l10n.routinesDone : l10n.routinesCheckOff,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: doneToday
                                ? HazelTheme.primary(context)
                                : HazelTheme.label(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyDaysChips extends StatelessWidget {
  const _MonthlyDaysChips({
    required this.prefix,
    required this.days,
    required this.accent,
  });

  final String prefix;
  final List<int> days;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final sorted = List<int>.from(days)..sort();
    final visible = sorted.take(5).toList();
    final overflow = sorted.length - visible.length;

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: HazelTheme.tertiaryBg(context),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            prefix,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: HazelTheme.secondaryLabel(context),
            ),
          ),
        ),
        ...visible.map(
          (day) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              context.isZh ? '$day日' : '$day',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ),
        if (overflow > 0)
          Text(
            '+$overflow',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: HazelTheme.secondaryLabel(context),
            ),
          ),
      ],
    );
  }
}
