import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/schedule_calendar.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import 'calendars_sheet.dart';

/// Compact, native iOS multi-select calendar filter strip.
///
/// Smart interaction for fast 1–2 calendar filtering:
/// - When **All** calendars are visible, tapping any calendar chip immediately
///   isolates that single calendar (1 tap to show 1 calendar).
/// - Tapping a second calendar chip adds it to the visible set (2 taps total to
///   show any 2 calendars while hiding the rest).
/// - Tapping the last remaining active calendar restores **All**.
/// - Long-pressing any chip always solos that calendar immediately.
class CalendarFilterBar extends StatelessWidget {
  const CalendarFilterBar({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  void _onTapCalendar(ScheduleCalendar calendar) {
    HapticFeedback.selectionClick();
    if (controller.allCalendarsVisible) {
      controller.showOnlyCalendar(calendar.id);
      return;
    }
    if (calendar.isVisible && controller.visibleCalendarsCount == 1) {
      controller.showAllCalendars();
      return;
    }
    controller.toggleCalendarVisibility(calendar.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final calendars = controller.calendars;
    final allVisible = controller.allCalendarsVisible;

    return SizedBox(
      height: 34,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              controller.showAllCalendars();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: allVisible
                  ? BoxDecoration(
                      color: HazelTheme.primary(context),
                      borderRadius: BorderRadius.circular(17),
                    )
                  : HazelTheme.cardDecoration(context, radius: 17),
              child: Text(
                l10n.filterAll,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: allVisible
                      ? CupertinoColors.white
                      : HazelTheme.secondaryLabel(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          ...calendars.map((calendar) {
            final selected = !allVisible && calendar.isVisible;
            final hidden = !allVisible && !calendar.isVisible;
            final dotColor = calendar.colorTag.color;

            return Padding(
              padding: const EdgeInsets.only(right: 7),
              child: GestureDetector(
                onTap: () => _onTapCalendar(calendar),
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  controller.showOnlyCalendar(calendar.id);
                },
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 140),
                  opacity: hidden ? 0.48 : 1.0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    alignment: Alignment.center,
                    decoration: HazelTheme.cardDecoration(
                      context,
                      radius: 17,
                      borderColor: selected
                          ? HazelTheme.primary(context)
                          : null,
                      borderWidth: selected ? 1.5 : 0.5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: hidden
                                ? CupertinoColors.transparent
                                : dotColor,
                            border: hidden
                                ? Border.all(color: dotColor, width: 1.4)
                                : null,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          calendar.name,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: hidden
                                ? HazelTheme.secondaryLabel(context)
                                : HazelTheme.label(context),
                          ),
                        ),
                        if (selected) ...[
                          const SizedBox(width: 4),
                          Icon(
                            CupertinoIcons.checkmark,
                            size: 12,
                            color: HazelTheme.primary(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              showCalendarsSheet(context, controller: controller);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              alignment: Alignment.center,
              decoration: HazelTheme.cardDecoration(context, radius: 17),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.slider_horizontal_3,
                    size: 13.5,
                    color: HazelTheme.primary(context),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    l10n.calendarsManageButton,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: HazelTheme.primary(context),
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
