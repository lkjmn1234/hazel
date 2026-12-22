import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'l10n/l10n_helpers.dart';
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
///
/// Only rebuilds [CupertinoApp] when theme or locale actually changes, avoiding
/// cascading root rebuilds on date selection, filter toggles, or item edits.
class HazelApp extends StatefulWidget {
  const HazelApp({
    super.key,
    required this.controller,
  });

  final ScheduleController controller;

  @override
  State<HazelApp> createState() => _HazelAppState();
}

class _HazelAppState extends State<HazelApp> {
  late HazelThemeMode _themeMode;
  late HazelLocaleMode _localeMode;
  late Widget _homeShell;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.controller.themeMode;
    _localeMode = widget.controller.localeMode;
    _homeShell = HomeShell(controller: widget.controller);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant HazelApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _themeMode = widget.controller.themeMode;
      _localeMode = widget.controller.localeMode;
      _homeShell = HomeShell(controller: widget.controller);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final nextTheme = widget.controller.themeMode;
    final nextLocale = widget.controller.localeMode;
    if (nextTheme != _themeMode || nextLocale != _localeMode) {
      setState(() {
        _themeMode = nextTheme;
        _localeMode = nextLocale;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final platformBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final resolvedBrightness = switch (_themeMode) {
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
      locale: _localeMode.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      scrollBehavior: const _HazelScrollBehavior(),
      home: _homeShell,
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
