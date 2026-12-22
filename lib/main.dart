import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_shell.dart';
import 'services/local_storage_service.dart';
import 'state/schedule_controller.dart';
import 'theme/hazel_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final controller = ScheduleController(storage);
  runApp(HazelApp(controller: controller));
}

/// Native iOS (Cupertino) root application widget for Hazel.
class HazelApp extends StatelessWidget {
  const HazelApp({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final platformBrightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        final resolvedBrightness = switch (controller.themeMode) {
          HazelThemeMode.system => platformBrightness,
          HazelThemeMode.light => Brightness.light,
          HazelThemeMode.dark => Brightness.dark,
        };
        final theme = resolvedBrightness == Brightness.dark
            ? HazelTheme.darkTheme()
            : HazelTheme.lightTheme();

        return CupertinoApp(
          title: 'Hazel',
          debugShowCheckedModeBanner: false,
          theme: theme,
          locale: controller.localeMode.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          scrollBehavior: const _HazelScrollBehavior(),
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}

class _HazelScrollBehavior extends CupertinoScrollBehavior {
  const _HazelScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
