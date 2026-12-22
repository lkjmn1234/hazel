import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../services/schedule_engine.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';

/// Native iOS horizontal 7-day strip showing dot indicators per day and
/// optional one-tap Clear Day / Clear Week / Restore utility controls.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.controller,
    required this.selectedDate,
    required this.onSelectDate,
    this.onClearDay,
    this.onClearWeek,
    this.onRestore,
    this.canRestore = false,
  });

  final ScheduleController controller;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback? onClearDay;
  final VoidCallback? onClearWeek;
  final VoidCallback? onRestore;
  final bool canRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ScheduleEngine.dateOnly(DateTime.now());
    final monday = selectedDate.subtract(
      Duration(days: selectedDate.weekday - DateTime.monday),
    );
    final weekDays = List<DateTime>.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    );
    final isViewingToday = ScheduleEngine.isSameDay(selectedDate, today);
    final showUtilityRow =
        onClearDay != null || onClearWeek != null || (canRestore && onRestore != null);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: HazelTheme.cardDecoration(context),
      child: Column(
        children: [
          Row(
            children: [
              CupertinoButton(
                padding: const EdgeInsets.all(4),
                minimumSize: const Size(30, 30),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onSelectDate(selectedDate.subtract(const Duration(days: 7)));
                },
                child: Icon(
                  CupertinoIcons.chevron_left,
                  size: 18,
                  color: HazelTheme.secondaryLabel(context),
                ),
              ),
              Expanded(
                child: Text(
                  HazelDateFormat.monthYear(context, selectedDate),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: HazelTheme.label(context),
                  ),
                ),
              ),
              if (!isViewingToday)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 26),
                    color: HazelTheme.primary(context).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      onSelectDate(today);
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
                padding: const EdgeInsets.all(4),
                minimumSize: const Size(30, 30),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onSelectDate(selectedDate.add(const Duration(days: 7)));
                },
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
            children: weekDays.map((day) {
              final isSelected = ScheduleEngine.isSameDay(day, selectedDate);
              final isToday = ScheduleEngine.isSameDay(day, today);
              final entries = controller.entriesForDate(day);
              final dotColors = entries
                  .map((e) => e.colorTag.color)
                  .toSet()
                  .take(3)
                  .toList();

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectDate(day);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      children: [
                        Text(
                          HazelDateFormat.weekdayInitial(context, day.weekday),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isToday
                                ? HazelTheme.primary(context)
                                : HazelTheme.secondaryLabel(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 34,
                          height: 34,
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
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 15,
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
                        const SizedBox(height: 5),
                        SizedBox(
                          height: 6,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dotColors
                                .map(
                                  (color) => Container(
                                    width: 5,
                                    height: 5,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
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
                  ),
                ),
              );
            }).toList(),
          ),
          if (showUtilityRow) ...[
            const SizedBox(height: 8),
            Container(
              height: 0.5,
              color: HazelTheme.separator(context).withValues(alpha: 0.5),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                if (onClearDay != null)
                  Flexible(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 26),
                      color: HazelTheme.tertiaryBg(context),
                      borderRadius: BorderRadius.circular(12),
                      onPressed: onClearDay,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.trash,
                              size: 12.5,
                              color: HazelTheme.secondaryLabel(context),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.clearDayButton,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (onClearDay != null && onClearWeek != null)
                  const SizedBox(width: 6),
                if (onClearWeek != null)
                  Flexible(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 26),
                      color: HazelTheme.tertiaryBg(context),
                      borderRadius: BorderRadius.circular(12),
                      onPressed: onClearWeek,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.clear_circled,
                              size: 12.5,
                              color: HazelTheme.secondaryLabel(context),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.clearWeekButton,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                if (canRestore && onRestore != null)
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 26),
                    color: HazelTheme.primary(context).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    onPressed: onRestore,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.arrow_uturn_left,
                          size: 12.5,
                          color: HazelTheme.primary(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.restoreButton,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: HazelTheme.primary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
