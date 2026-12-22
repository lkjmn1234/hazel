import 'package:flutter_test/flutter_test.dart';
import 'package:hazel/models/booking.dart';
import 'package:hazel/models/routine.dart';
import 'package:hazel/models/schedule_calendar.dart';
import 'package:hazel/models/schedule_item.dart';
import 'package:hazel/services/local_storage_service.dart';
import 'package:hazel/services/schedule_engine.dart';
import 'package:hazel/state/schedule_controller.dart';
import 'package:hazel/theme/hazel_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ScheduleEngine recurrence', () {
    test('weekdays recurrence matches Mon-Fri and skips weekends', () {
      final standup = ScheduleItem(
        id: 'itm-1',
        title: 'Standup',
        kind: ScheduleItemKind.event,
        startTime: DateTime(2026, 12, 21, 9, 0), // Monday
        endTime: DateTime(2026, 12, 21, 9, 15),
        recurrence: RecurrenceRule.weekdays,
      );

      expect(
        ScheduleEngine.itemOccursOnDate(standup, DateTime(2026, 12, 21)),
        isTrue,
      );
      expect(
        ScheduleEngine.itemOccursOnDate(standup, DateTime(2026, 12, 25)),
        isTrue,
      );
      expect(
        ScheduleEngine.itemOccursOnDate(standup, DateTime(2026, 12, 26)), // Sat
        isFalse,
      );
      expect(
        ScheduleEngine.itemOccursOnDate(standup, DateTime(2026, 12, 27)), // Sun
        isFalse,
      );
    });

    test('monthly recurrence clamps Jan 31 to Feb 28 in non-leap year', () {
      final bill = ScheduleItem(
        id: 'itm-month',
        title: 'Monthly Review',
        kind: ScheduleItemKind.event,
        startTime: DateTime(2026, 1, 31, 10, 0),
        endTime: DateTime(2026, 1, 31, 11, 0),
        recurrence: RecurrenceRule.monthly,
      );

      expect(
        ScheduleEngine.itemOccursOnDate(bill, DateTime(2026, 2, 28)),
        isTrue,
      );
      expect(
        ScheduleEngine.itemOccursOnDate(bill, DateTime(2026, 2, 27)),
        isFalse,
      );
      expect(
        ScheduleEngine.itemOccursOnDate(bill, DateTime(2026, 3, 31)),
        isTrue,
      );
    });
  });

  group('ScheduleEngine availability & conflict checks', () {
    final tuesday = DateTime(2026, 12, 22);
    const availability = AvailabilitySettings(
      workingDays: [1, 2, 3, 4, 5],
      startMinute: 9 * 60,
      endMinute: 12 * 60,
      bufferMinutes: 15,
      slotIntervalMinutes: 30,
    );

    test('returns empty slots on non-working weekend day', () {
      final saturday = DateTime(2026, 12, 26);
      final slots = ScheduleEngine.computeAvailableSlots(
        day: saturday,
        durationMinutes: 30,
        availability: availability,
        items: const [],
        bookings: const [],
        routines: const [],
        nowOverride: DateTime(2026, 12, 22, 8, 0),
      );
      expect(slots, isEmpty);
    });

    test(
      'excludes slots overlapping protected routines, events, and buffered bookings',
      () {
        final protectedRoutine = RoutineBlock(
          id: 'rtn-deep',
          title: 'Deep Work',
          startMinute: 9 * 60 + 30,
          durationMinutes: 60, // 9:30 - 10:30
          weekdays: const [1, 2, 3, 4, 5],
          blocksBookings: true,
        );
        final unprotectedRoutine = RoutineBlock(
          id: 'rtn-open',
          title: 'Open Inbox',
          startMinute: 11 * 60 + 30,
          durationMinutes: 30,
          weekdays: const [1, 2, 3, 4, 5],
          blocksBookings: false,
        );
        final existingBooking = Booking(
          id: 'bk-1',
          title: 'Dentist Checkup',
          withWhom: 'Smile Clinic',
          startTime: DateTime(2026, 12, 22, 10, 30),
          endTime: DateTime(2026, 12, 22, 11, 0),
          status: BookingStatus.confirmed,
        );
        final cancelledBooking = Booking(
          id: 'bk-2',
          title: 'Haircut',
          withWhom: 'Atelier',
          startTime: DateTime(2026, 12, 22, 9, 0),
          endTime: DateTime(2026, 12, 22, 9, 30),
          status: BookingStatus.cancelled,
        );

        final slots = ScheduleEngine.computeAvailableSlots(
          day: tuesday,
          durationMinutes: 30,
          availability: availability,
          items: const [],
          bookings: [existingBooking, cancelledBooking],
          routines: [protectedRoutine, unprotectedRoutine],
          nowOverride: DateTime(2026, 12, 22, 8, 0),
        );

        final starts = slots
            .map(
              (s) =>
                  '${s.startTime.hour}:${s.startTime.minute.toString().padLeft(2, '0')}',
            )
            .toList();

        // 9:00 is free (cancelled booking doesn't block).
        // 9:30 & 10:00 blocked by Deep Work (9:30-10:30).
        // 10:30 blocked by booking; 11:00 blocked by 15m post-booking buffer (ends 11:15).
        // 11:30 is free (unprotected routine doesn't block).
        expect(starts, ['9:00', '11:30']);
      },
    );

    test(
      'findConflicts detects overlapping event while honoring excludeSourceId',
      () {
        final event = ScheduleItem(
          id: 'itm-sync',
          title: 'Roadmap Sync',
          kind: ScheduleItemKind.event,
          startTime: DateTime(2026, 12, 22, 11, 0),
          endTime: DateTime(2026, 12, 22, 12, 0),
        );

        final conflicts = ScheduleEngine.findConflicts(
          start: DateTime(2026, 12, 22, 11, 30),
          end: DateTime(2026, 12, 22, 12, 30),
          items: [event],
          bookings: const [],
          routines: const [],
        );
        expect(conflicts.length, 1);
        expect(conflicts.first.sourceId, 'itm-sync');

        final selfExcluded = ScheduleEngine.findConflicts(
          start: DateTime(2026, 12, 22, 11, 30),
          end: DateTime(2026, 12, 22, 12, 30),
          items: [event],
          bookings: const [],
          routines: const [],
          excludeSourceId: 'itm-sync',
        );
        expect(selfExcluded, isEmpty);
      },
    );
  });

  group('ScheduleEngine streaks & persistence', () {
    test('routine streak skips unscheduled weekend days', () {
      final routine = RoutineBlock(
        id: 'rtn-weekday',
        title: 'Deep Work',
        startMinute: 9 * 60,
        durationMinutes: 90,
        weekdays: const [1, 2, 3, 4, 5],
        completedDateKeys: const [
          '2026-12-17', // Thu
          '2026-12-18', // Fri
          '2026-12-21', // Mon
        ],
      );

      final streak = ScheduleEngine.computeRoutineStreak(
        routine,
        referenceDay: DateTime(2026, 12, 21),
      );
      expect(streak, 3);
    });

    test('LocalStorageService round-trips full snapshot cleanly', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final storage = LocalStorageService(prefs);

      expect(storage.load(), isNull);

      final sample = LocalStorageService.createSampleSnapshot(
        anchorDate: DateTime(2026, 12, 22),
      );
      final modified = HazelSnapshot(
        items: sample.items,
        bookings: sample.bookings,
        routines: sample.routines,
        availability: sample.availability.copyWith(bufferMinutes: 30),
        themeMode: HazelThemeMode.dark,
        defaultReminder: ReminderLead.thirtyMin,
      );

      await storage.save(modified);
      final restored = storage.load();

      expect(restored, isNotNull);
      expect(restored!.items.length, sample.items.length);
      expect(restored.bookings.length, sample.bookings.length);
      expect(restored.routines.length, sample.routines.length);
      expect(restored.availability.bufferMinutes, 30);
      expect(restored.themeMode, HazelThemeMode.dark);
      expect(restored.defaultReminder, ReminderLead.thirtyMin);
    });

    test('clearDay and clearWeek skip target dates cleanly and restore completely', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final storage = LocalStorageService(prefs);
      final today = DateTime(2026, 12, 22); // Tuesday
      final tomorrow = DateTime(2026, 12, 23); // Wednesday
      final nextWeek = DateTime(2026, 12, 29); // Next Tuesday

      await storage.save(
        LocalStorageService.createSampleSnapshot(anchorDate: today),
      );
      final controller = ScheduleController(storage, initialDate: today);

      final initialTodayCount = controller.entriesForDate(today).length;
      final initialTomorrowCount = controller.entriesForDate(tomorrow).length;
      expect(initialTodayCount, greaterThan(0));
      expect(initialTomorrowCount, greaterThan(0));

      // Clear Day removes today's items/bookings/routines without touching tomorrow.
      final clearedDay = await controller.clearDay(today);
      expect(clearedDay, isTrue);
      expect(controller.canRestoreCleared, isTrue);
      expect(controller.entriesForDate(today), isEmpty);
      expect(controller.entriesForDate(tomorrow).length, initialTomorrowCount);

      // Restore brings back every item on today.
      final restoredDay = await controller.restoreLastCleared();
      expect(restoredDay, isTrue);
      expect(controller.canRestoreCleared, isFalse);
      expect(controller.entriesForDate(today).length, initialTodayCount);

      // Clear Week empties both today and tomorrow while keeping next week intact.
      final clearedWeek = await controller.clearWeek(today);
      expect(clearedWeek, isTrue);
      expect(controller.entriesForDate(today), isEmpty);
      expect(controller.entriesForDate(tomorrow), isEmpty);
      expect(controller.entriesForDate(nextWeek), isNotEmpty);

      // Restore brings back the whole week.
      await controller.restoreLastCleared();
      expect(controller.entriesForDate(today).length, initialTodayCount);
      expect(controller.entriesForDate(tomorrow).length, initialTomorrowCount);
    });

    test('monthly routine matches chosen days and clamps day 31 in shorter months', () {
      const monthly = RoutineBlock(
        id: 'rtn-m',
        title: 'Monthly Rent & Bills',
        startMinute: 10 * 60,
        durationMinutes: 30,
        frequency: RoutineFrequency.monthly,
        monthDays: [1, 15, 31],
      );

      expect(monthly.occursOn(DateTime(2026, 1, 1)), isTrue);
      expect(monthly.occursOn(DateTime(2026, 1, 15)), isTrue);
      expect(monthly.occursOn(DateTime(2026, 1, 31)), isTrue);
      expect(monthly.occursOn(DateTime(2026, 1, 10)), isFalse);
      // February 2026 has 28 days — day 31 clamps cleanly to Feb 28.
      expect(monthly.occursOn(DateTime(2026, 2, 28)), isTrue);
      expect(monthly.occursOn(DateTime(2026, 2, 27)), isFalse);
      // April has 30 days — day 31 clamps cleanly to Apr 30.
      expect(monthly.occursOn(DateTime(2026, 4, 30)), isTrue);

      final roundTripped = RoutineBlock.fromJson(monthly.toJson());
      expect(roundTripped.frequency, RoutineFrequency.monthly);
      expect(roundTripped.monthDays, [1, 15, 31]);
    });

    test(
      'multi-calendar visibility filters entries & summary while preserving conflict checks and reassignment on delete',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();
        final storage = LocalStorageService(prefs);
        final today = DateTime(2026, 12, 22); // Tuesday

        await storage.save(
          LocalStorageService.createSampleSnapshot(anchorDate: today),
        );
        final controller = ScheduleController(storage, initialDate: today);

        expect(controller.calendars.length, 4);
        expect(controller.allCalendarsVisible, isTrue);

        // Solo Work calendar (1 visible).
        await controller.showOnlyCalendar(ScheduleCalendar.defaultWorkId);
        expect(controller.allCalendarsVisible, isFalse);
        expect(controller.visibleCalendarsCount, 1);

        final workEntries = controller.entriesForDate(today);
        expect(workEntries, isNotEmpty);
        expect(
          workEntries.every(
            (e) => e.calendarId == ScheduleCalendar.defaultWorkId,
          ),
          isTrue,
        );
        // Dentist Checkup (Health, 14:00-15:00) is hidden from timeline...
        expect(workEntries.any((e) => e.title == 'Dentist Checkup'), isFalse);
        expect(controller.summarizeDay(today).activeBookingsCount, 0);
        // ...yet conflict detection still prevents double-booking 14:00-15:00!
        final conflicts = controller.findConflicts(
          start: DateTime(2026, 12, 22, 14, 15),
          end: DateTime(2026, 12, 22, 14, 45),
        );
        expect(conflicts.any((c) => c.title == 'Dentist Checkup'), isTrue);

        // Enable a second calendar (Health) -> 2 visible, Personal & Family hidden.
        await controller.toggleCalendarVisibility(
          ScheduleCalendar.defaultHealthId,
        );
        expect(controller.visibleCalendarsCount, 2);
        final workAndHealth = controller.entriesForDate(today);
        expect(
          workAndHealth.every(
            (e) =>
                e.calendarId == ScheduleCalendar.defaultWorkId ||
                e.calendarId == ScheduleCalendar.defaultHealthId,
          ),
          isTrue,
        );
        expect(workAndHealth.any((e) => e.title == 'Dentist Checkup'), isTrue);
        expect(
          workAndHealth.any((e) => e.title == 'Product Roadmap Sync'),
          isTrue,
        );
        expect(
          workAndHealth.any((e) => e.title == 'Monthly Budget & Bills'),
          isFalse,
        );

        // Persistence round-trip keeps exact calendar visibility state.
        final reloaded = ScheduleController(storage, initialDate: today);
        expect(reloaded.visibleCalendarIds, {
          ScheduleCalendar.defaultWorkId,
          ScheduleCalendar.defaultHealthId,
        });

        // Creating a custom calendar, assigning an item, and deleting it
        // reassigns orphaned items safely to the first remaining calendar.
        final custom = await reloaded.saveCalendar(
          const ScheduleCalendar(
            id: '',
            name: 'Side Project',
            colorTag: HazelColorTag.indigo,
          ),
        );
        await reloaded.saveItem(
          ScheduleItem(
            id: '',
            title: 'Ship Prototype',
            kind: ScheduleItemKind.event,
            startTime: DateTime(2026, 12, 22, 16, 0),
            endTime: DateTime(2026, 12, 22, 16, 30),
            calendarId: custom.id,
          ),
        );
        expect(reloaded.entryCountForCalendar(custom.id), 1);

        final deleted = await reloaded.deleteCalendar(custom.id);
        expect(deleted, isTrue);
        final reassigned = reloaded.items.firstWhere(
          (i) => i.title == 'Ship Prototype',
        );
        expect(reassigned.calendarId, reloaded.calendars.first.id);

        // Cannot delete the last remaining calendar.
        while (reloaded.calendars.length > 1) {
          await reloaded.deleteCalendar(reloaded.calendars.last.id);
        }
        expect(
          await reloaded.deleteCalendar(reloaded.calendars.first.id),
          isFalse,
        );
      },
    );
  });
}
