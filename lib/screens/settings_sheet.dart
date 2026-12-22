import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/l10n_helpers.dart';
import '../models/schedule_item.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import '../widgets/calendars_sheet.dart';
import '../widgets/hazel_modal_route.dart';

/// Opens Hazel's native iOS grouped settings modal sheet.
Future<void> showSettingsSheet(
  BuildContext context, {
  required ScheduleController controller,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    hazelModalRoute<void>(
      builder: (_) => _SettingsSheet(controller: controller),
    ),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.controller});

  final ScheduleController controller;

  Future<void> _pickDefaultReminder(BuildContext context) async {
    final l10n = context.l10n;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        title: Text(l10n.settingsDefaultAlertTitle),
        actions: ReminderLead.values
            .map(
              (lead) => CupertinoActionSheetAction(
                onPressed: () {
                  controller.setDefaultReminder(lead);
                  Navigator.of(popupContext).pop();
                },
                child: Text(l10n.reminderLabel(lead)),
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

  Future<void> _confirmResetDemo(BuildContext context) async {
    final l10n = context.l10n;
    final useZh = context.isZh;
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.dialogLoadSampleTitle),
        content: Text(l10n.dialogLoadSampleBody),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.dialogLoadSampleAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.loadSampleData(traditionalChinese: useZh);
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.dialogClearAllTitle),
        content: Text(l10n.dialogClearAllBody),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.dialogClearAllAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearAllScheduleData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final l10n = context.l10n;
        final availability = controller.availability;
        final hoursText =
            '${HazelDateFormat.minutesOfDay(context, availability.startMinute)} – ${HazelDateFormat.minutesOfDay(context, availability.endMinute)}';
        final totalStored =
            controller.items.length +
            controller.bookings.length +
            controller.routines.length;

        return CupertinoPageScaffold(
          backgroundColor: HazelTheme.groupedBg(context),
          navigationBar: CupertinoNavigationBar(
            transitionBetweenRoutes: false,
            backgroundColor: HazelTheme.barBg(context),
            middle: Text(l10n.settingsTitle),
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
                  header: Text(l10n.settingsLanguageHeader),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: CupertinoSlidingSegmentedControl<HazelLocaleMode>(
                        groupValue: controller.localeMode,
                        onValueChanged: (mode) {
                          if (mode != null) controller.setLocaleMode(mode);
                        },
                        children: {
                          for (final mode in HazelLocaleMode.values)
                            mode: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 6,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.localeLabel(mode),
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
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  backgroundColor: HazelTheme.groupedBg(context),
                  decoration: HazelTheme.sectionDecoration(context),
                  header: Text(l10n.settingsAppearanceHeader),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: CupertinoSlidingSegmentedControl<HazelThemeMode>(
                        groupValue: controller.themeMode,
                        onValueChanged: (mode) {
                          if (mode != null) controller.setThemeMode(mode);
                        },
                        children: {
                          for (final mode in HazelThemeMode.values)
                            mode: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.themeLabel(mode),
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
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  backgroundColor: HazelTheme.groupedBg(context),
                  decoration: HazelTheme.sectionDecoration(context),
                  header: Text(l10n.settingsDefaultsHeader),
                  children: [
                    CupertinoListTile(
                      leading: Icon(
                        CupertinoIcons.square_stack_3d_up,
                        color: HazelTheme.primary(context),
                      ),
                      title: Text(l10n.settingsCalendarsTitle),
                      additionalInfo: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 145),
                        child: Text(
                          l10n.calendarsVisibleSummary(
                            controller.visibleCalendarsCount,
                            controller.calendars.length,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => showCalendarsSheet(
                        context,
                        controller: controller,
                      ),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.bell),
                      title: Text(l10n.settingsDefaultAlert),
                      additionalInfo: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 145),
                        child: Text(
                          l10n.reminderLabel(controller.defaultReminder),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _pickDefaultReminder(context),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.clock),
                      title: Text(l10n.settingsBookingHours),
                      subtitle: Text(
                        l10n.settingsHoursBuffer(
                          hoursText,
                          availability.bufferMinutes,
                        ),
                      ),
                      additionalInfo: Text(
                        l10n.settingsDaysPerWeek(
                          availability.workingDays.length,
                        ),
                      ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  backgroundColor: HazelTheme.groupedBg(context),
                  decoration: HazelTheme.sectionDecoration(context),
                  header: Text(l10n.settingsStorageHeader),
                  footer: Text(l10n.settingsStorageFooter),
                  children: [
                    CupertinoListTile(
                      leading: Icon(
                        CupertinoIcons.lock_shield_fill,
                        color: HazelTheme.primary(context),
                      ),
                      title: Text(l10n.settingsOfflineMode),
                      additionalInfo: Text(l10n.itemCount(totalStored)),
                    ),
                    if (controller.canRestoreCleared)
                      CupertinoListTile(
                        leading: Icon(
                          CupertinoIcons.arrow_uturn_left,
                          color: HazelTheme.primary(context),
                        ),
                        title: Text(
                          l10n.settingsRestoreCleared,
                          style: TextStyle(color: HazelTheme.primary(context)),
                        ),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () async {
                          await controller.restoreLastCleared();
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      ),
                    CupertinoListTile(
                      leading: Icon(
                        CupertinoIcons.sparkles,
                        color: HazelTheme.primary(context),
                      ),
                      title: Text(l10n.settingsReloadSample),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _confirmResetDemo(context),
                    ),
                    CupertinoListTile(
                      leading: Icon(
                        CupertinoIcons.trash,
                        color: CupertinoColors.systemRed.resolveFrom(context),
                      ),
                      title: Text(
                        l10n.settingsClearAll,
                        style: TextStyle(
                          color: CupertinoColors.systemRed.resolveFrom(context),
                        ),
                      ),
                      onTap: () => _confirmClearAll(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
