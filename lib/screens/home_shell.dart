import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/l10n_helpers.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import 'bookings_screen.dart';
import 'calendar_screen.dart';
import 'routines_screen.dart';
import 'today_screen.dart';

/// Root native iOS tab bar shell hosting Hazel's four scheduling modules.
class HomeShell extends StatelessWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        activeColor: HazelTheme.primary(context),
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.today),
            label: l10n.tabToday,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.calendar),
            label: l10n.tabCalendar,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.person_2),
            label: l10n.tabBookings,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.timer),
            label: l10n.tabRoutines,
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return CupertinoTabView(
          builder: (context) => switch (index) {
            0 => TodayScreen(controller: controller),
            1 => CalendarScreen(controller: controller),
            2 => BookingsScreen(controller: controller),
            _ => RoutinesScreen(controller: controller),
          },
        );
      },
    );
  }
}
