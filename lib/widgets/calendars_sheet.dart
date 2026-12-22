import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

import '../l10n/l10n_helpers.dart';
import '../models/schedule_calendar.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import 'hazel_modal_route.dart';

/// Opens Hazel's native iOS multi-calendar manager sheet to toggle which
/// calendars are shown and to add, rename, recolor, or delete calendars.
Future<void> showCalendarsSheet(
  BuildContext context, {
  required ScheduleController controller,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    hazelModalRoute<void>(
      builder: (_) => _CalendarsSheet(controller: controller),
    ),
  );
}

class _CalendarsSheet extends StatelessWidget {
  const _CalendarsSheet({required this.controller});

  final ScheduleController controller;

  Future<void> _showCalendarEditor(
    BuildContext context, {
    ScheduleCalendar? existing,
  }) async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var colorTag = existing?.colorTag ?? HazelColorTag.pink;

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
                    ? l10n.calendarsNewTitle
                    : l10n.calendarsEditTitle,
              ),
              trailing: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  await controller.saveCalendar(
                    ScheduleCalendar(
                      id: existing?.id ?? '',
                      name: name,
                      colorTag: colorTag,
                      isVisible: existing?.isVisible ?? true,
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
                    header: Text(l10n.calendarsTitle.toUpperCase()),
                    children: [
                      CupertinoTextFormFieldRow(
                        controller: nameCtrl,
                        placeholder: l10n.calendarsNamePlaceholder,
                        textCapitalization: TextCapitalization.words,
                        autofocus: !kIsWeb && existing == null,
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    backgroundColor: HazelTheme.groupedBg(sheetContext),
                    decoration: HazelTheme.sectionDecoration(sheetContext),
                    header: Text(l10n.entryBookingColorHeader),
                    children: [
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
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setModalState(() => colorTag = tag);
                              },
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
                  if (existing != null && controller.calendars.length > 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: CupertinoButton(
                        color: CupertinoColors.systemRed
                            .resolveFrom(sheetContext)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        onPressed: () async {
                          final confirmed = await showCupertinoDialog<bool>(
                            context: sheetContext,
                            builder: (dialogContext) => CupertinoAlertDialog(
                              title: Text(l10n.calendarsDeleteConfirmTitle),
                              content: Text(
                                l10n.calendarsDeleteConfirmBody(existing.name),
                              ),
                              actions: [
                                CupertinoDialogAction(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  child: Text(l10n.actionCancel),
                                ),
                                CupertinoDialogAction(
                                  isDestructiveAction: true,
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(true),
                                  child: Text(l10n.actionDelete),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await controller.deleteCalendar(existing.id);
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          }
                        },
                        child: Text(
                          l10n.calendarsDeleteButton,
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
        final calendars = controller.calendars;

        return CupertinoPageScaffold(
          backgroundColor: HazelTheme.groupedBg(context),
          navigationBar: CupertinoNavigationBar(
            transitionBetweenRoutes: false,
            backgroundColor: HazelTheme.barBg(context),
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showCalendarEditor(context),
              child: const Icon(CupertinoIcons.plus, size: 22),
            ),
            middle: Text(l10n.calendarsTitle),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.actionDone,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                CupertinoListSection.insetGrouped(
                  backgroundColor: HazelTheme.groupedBg(context),
                  decoration: HazelTheme.sectionDecoration(context),
                  header: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.calendarsListHeader,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!controller.allCalendarsVisible) ...[
                        const SizedBox(width: 8),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 22),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            controller.showAllCalendars();
                          },
                          child: Text(
                            l10n.calendarsShowAll,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  footer: Text(l10n.calendarsListFooter),
                  children: calendars.map((calendar) {
                    final count = controller.entryCountForCalendar(calendar.id);
                    return CupertinoListTile(
                      leading: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: calendar.colorTag.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(calendar.name),
                      subtitle: Text(l10n.itemCount(count)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: const Size(0, 26),
                            color: HazelTheme.tertiaryBg(context),
                            borderRadius: BorderRadius.circular(10),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              controller.showOnlyCalendar(calendar.id);
                            },
                            child: Text(
                              l10n.calendarsShowOnly,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: HazelTheme.secondaryLabel(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CupertinoSwitch(
                            activeTrackColor: HazelTheme.primary(context),
                            value: calendar.isVisible,
                            onChanged: (_) {
                              HapticFeedback.selectionClick();
                              controller.toggleCalendarVisibility(calendar.id);
                            },
                          ),
                        ],
                      ),
                      onTap: () =>
                          _showCalendarEditor(context, existing: calendar),
                    );
                  }).toList(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: CupertinoButton(
                    color: HazelTheme.cardBg(context),
                    borderRadius: BorderRadius.circular(14),
                    onPressed: () => _showCalendarEditor(context),
                    child: Text(
                      l10n.calendarsAddButton,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: HazelTheme.primary(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
