import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hazel/main.dart';
import 'package:hazel/services/local_storage_service.dart';
import 'package:hazel/state/schedule_controller.dart';
import 'package:hazel/widgets/calendar_filter_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ScheduleController> buildTestController() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs);
    return ScheduleController(storage);
  }

  testWidgets('Hazel renders all four native Cupertino tabs cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await buildTestController();
    await tester.pumpWidget(HazelApp(controller: controller));
    await tester.pumpAndSettle();

    // Today tab shows MEMOS pinned above TIMELINE and all 4 tappable pulse stats.
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Memos'), findsOneWidget);
    expect(find.text('Product Roadmap Sync'), findsOneWidget);
    expect(find.text('TIMELINE'), findsOneWidget);
    expect(find.text('MEMOS'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('MEMOS')).dy,
      lessThan(tester.getTopLeft(find.text('TIMELINE')).dy),
    );
    expect(find.text('Release Checklist Memo'), findsOneWidget);
    expect(find.text('+ Memo'), findsOneWidget);

    // One-tap Clear Day empties Today and shows Restore; tapping empty stat does not scroll.
    await tester.tap(find.text('Clear Day'));
    await tester.pumpAndSettle();
    expect(find.text('Clear Schedule'), findsOneWidget);
    expect(find.text('Restore'), findsWidgets);

    final emptyTimelineYBefore = tester.getTopLeft(find.text('TIMELINE')).dy;
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('TIMELINE')).dy, emptyTimelineYBefore);

    await tester.tap(find.text('Restore').first);
    await tester.pumpAndSettle();
    expect(find.text('Product Roadmap Sync'), findsOneWidget);
    expect(find.text('Release Checklist Memo'), findsOneWidget);

    // Tapping Events stat tile smoothly scrolls to the event card on the timeline.
    final beforeY = tester.getTopLeft(find.text('Product Roadmap Sync')).dy;
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    final afterY = tester.getTopLeft(find.text('Product Roadmap Sync')).dy;
    expect(afterY, lessThan(beforeY));
    await tester.pumpAndSettle(const Duration(milliseconds: 1200));

    // Switch to Calendar tab.
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Upcoming Agenda'), findsOneWidget);

    // Toggle to Upcoming Agenda view.
    await tester.tap(find.text('Upcoming Agenda'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings'), findsWidgets);

    // Switch to Bookings tab.
    await tester.tap(find.text('Bookings').last);
    await tester.pumpAndSettle();
    expect(find.text('Book Slot'), findsOneWidget);
    expect(find.text('Availability'), findsOneWidget);
    expect(find.text('Dentist Checkup'), findsOneWidget);

    // Switch to Book Slot sub-view — free-text input with no predefined services.
    await tester.tap(find.text('Book Slot'));
    await tester.pumpAndSettle();
    expect(find.text('1. BOOKING & DURATION'), findsOneWidget);
    expect(find.text('2. CHOOSE DATE'), findsOneWidget);

    // Switch to Routines tab and open monthly day picker editor.
    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('RECURRING TIME BLOCKS'), findsOneWidget);
    expect(find.text('Deep Work Block'), findsOneWidget);
    expect(find.text('Monthly Budget & Bills'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.plus).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('31'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('Creating a custom booking from Today adds it to the schedule', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await buildTestController();
    await tester.pumpWidget(HazelApp(controller: controller));
    await tester.pumpAndSettle();

    // Open New Schedule sheet via quick-add Booking chip.
    await tester.tap(find.text('+ Booking'));
    await tester.pumpAndSettle();

    expect(find.text('BOOKING DETAILS'), findsOneWidget);

    await tester.enterText(
      find.byType(CupertinoTextField).first,
      'Yoga Class Reservation',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Yoga Class Reservation'), findsOneWidget);
  });

  testWidgets('Availability and Settings views render cleanly on 390x844', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await buildTestController();
    await tester.pumpWidget(HazelApp(controller: controller));
    await tester.pumpAndSettle();

    // Open Settings modal from Today gear button.
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Offline-First Mode'), findsOneWidget);

    // Switch to Dark mode and close settings.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Open Bookings -> Availability sub-tab (no preset services section).
    await tester.tap(find.text('Bookings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Availability'));
    await tester.pumpAndSettle();
    expect(find.text('BOOKABLE DAYS'), findsOneWidget);
    expect(find.text('Slot Interval'), findsOneWidget);
    expect(find.text('APPOINTMENT SERVICES'), findsNothing);
  });

  testWidgets('Switching to Traditional Chinese localizes all tabs cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await buildTestController();
    await tester.pumpWidget(HazelApp(controller: controller));
    await tester.pumpAndSettle();

    // Open Settings and select 繁體中文.
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(find.text('繁體中文'));
    await tester.pumpAndSettle();
    expect(find.text('設定'), findsOneWidget);
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    // Verify Today tab in Traditional Chinese.
    expect(find.text('今天'), findsWidgets);
    expect(find.text('時間軸'), findsOneWidget);

    // Calendar tab.
    await tester.tap(find.text('行事曆'));
    await tester.pumpAndSettle();
    expect(find.text('月檢視'), findsOneWidget);
    expect(find.text('近期日程'), findsOneWidget);

    // Bookings tab.
    await tester.tap(find.text('預約').last);
    await tester.pumpAndSettle();
    expect(find.text('預約紀錄'), findsOneWidget);
    expect(find.text('預約時段'), findsOneWidget);
    await tester.tap(find.text('預約時段'));
    await tester.pumpAndSettle();
    expect(find.text('1. 預約內容與時長'), findsOneWidget);

    // Routines tab.
    await tester.tap(find.text('日常').last);
    await tester.pumpAndSettle();
    expect(find.text('固定時間區塊與日常'), findsOneWidget);
  });

  testWidgets(
    'Multi-calendar filter bar shows 1-2 selected calendars and manages custom calendars',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = await buildTestController();
      await tester.pumpWidget(HazelApp(controller: controller));
      await tester.pumpAndSettle();

      final filterBar = find.byType(CalendarFilterBar);
      expect(filterBar, findsOneWidget);

      // Initially all calendars visible -> Work, Health, Family, Personal entries appear.
      expect(find.text('Product Roadmap Sync'), findsOneWidget);
      expect(find.text('Dentist Checkup'), findsOneWidget);
      expect(find.text('Monthly Budget & Bills'), findsOneWidget);

      // 1 tap on Work solos Work and hides Health & Family.
      await tester.tap(
        find.descendant(of: filterBar, matching: find.text('Work')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Product Roadmap Sync'), findsOneWidget);
      expect(find.text('Dentist Checkup'), findsNothing);
      expect(find.text('Monthly Budget & Bills'), findsNothing);

      // 2nd tap on Health shows both Work + Health while still hiding Family.
      final healthChip = find.descendant(
        of: filterBar,
        matching: find.text('Health'),
      );
      await tester.ensureVisible(healthChip);
      await tester.pumpAndSettle();
      await tester.tap(healthChip);
      await tester.pumpAndSettle();
      expect(find.text('Product Roadmap Sync'), findsOneWidget);
      expect(find.text('Dentist Checkup'), findsOneWidget);
      expect(find.text('Monthly Budget & Bills'), findsNothing);

      // Switching to Calendar tab honors the same 2 visible calendars.
      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Product Roadmap Sync'), findsOneWidget);
      expect(find.text('Dentist Checkup'), findsOneWidget);
      expect(find.text('Monthly Budget & Bills'), findsNothing);

      // Tap All in Calendar's filter bar to restore all calendars.
      final calFilterBar = find.byType(CalendarFilterBar).last;
      final allChip = find.descendant(
        of: calFilterBar,
        matching: find.text('All'),
      );
      await tester.ensureVisible(allChip);
      await tester.pumpAndSettle();
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      expect(find.text('Monthly Budget & Bills'), findsOneWidget);

      // Open Calendars Manager sheet and create a custom calendar.
      await tester.tap(find.byIcon(CupertinoIcons.slider_horizontal_3).first);
      await tester.pumpAndSettle();
      expect(find.text('Calendars'), findsOneWidget);
      await tester.tap(find.text('+ Add Calendar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(CupertinoTextField).first,
        'Side Hustle',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Side Hustle'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    },
  );
}
