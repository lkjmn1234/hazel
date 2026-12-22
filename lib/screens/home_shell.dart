import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../l10n/l10n_helpers.dart';
import '../state/schedule_controller.dart';
import '../theme/hazel_theme.dart';
import 'bookings_screen.dart';
import 'calendar_screen.dart';
import 'routines_screen.dart';
import 'today_screen.dart';

/// Root native iOS tab bar shell hosting Hazel's four scheduling modules.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static bool _prewarmedZh = false;

  // Common Traditional Chinese characters appearing in modals/secondary tabs
  // (Add Item, Settings, Calendar, Bookings, Routines, Calendars Manager).
  // Laying them out once offscreen after first frame on Web lets Flutter's
  // FontFallbackManager download any missing woff2 slices silently in the
  // background instead of stalling mid-animation when opening "+ Add".
  static const String _zhUiPrewarmSample =
      '新增排程編輯取消儲存完成刪除行程備忘待辦預約日常行事曆設定'
      '地點全天固定至時間開始結束重複提醒保護樣式所屬日曆阻擋重疊'
      '分類管理全部顯示只看個人工作家庭健康顏色備註內容時長選擇日期'
      '可預約時段紀錄開放緩衝間隔每週每月固定區塊語言外觀淺色深色跟隨系統'
      '離線模式重新載入範例清空當天當週回復與時間重疊請輸入標題確定關閉';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (kIsWeb && !_prewarmedZh && context.isZh) {
      _prewarmedZh = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final painter = TextPainter(
          text: const TextSpan(
            text: _zhUiPrewarmSample,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.dispose();
      });
    }
  }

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
            0 => TodayScreen(controller: widget.controller),
            1 => CalendarScreen(controller: widget.controller),
            2 => BookingsScreen(controller: widget.controller),
            _ => RoutinesScreen(controller: widget.controller),
          },
        );
      },
    );
  }
}
