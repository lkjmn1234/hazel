import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// App-wide appearance preference.
enum HazelThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  const HazelThemeMode(this.label);
  final String label;

  static HazelThemeMode fromName(String? value) {
    return HazelThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => HazelThemeMode.system,
    );
  }
}

/// Tasteful iOS accent swatches for user-assigned item categories.
enum HazelColorTag {
  pink('Rose Pink', 0xFFE84384),
  blue('Sky Blue', 0xFF007AFF),
  indigo('Indigo', 0xFF5856D6),
  teal('Teal', 0xFF30B0C7),
  green('Mint', 0xFF34C759),
  orange('Amber', 0xFFFF9500),
  purple('Plum', 0xFFAF52DE),
  hazel('Hazel', 0xFF9C6B3B);

  const HazelColorTag(this.label, this.hexValue);

  final String label;
  final int hexValue;

  Color get color => Color(hexValue);

  static HazelColorTag fromName(String? value) {
    return HazelColorTag.values.firstWhere(
      (tag) => tag.name == value,
      orElse: () => HazelColorTag.pink,
    );
  }
}

/// Minimalist native iOS Cupertino theme: calm neutral Apple surfaces paired
/// with restrained rose-pink reserved for interactive buttons and controls.
class HazelTheme {
  static const Color brandAccent = Color(0xFFE84384);
  static const Color brandAccentDark = Color(0xFFFF5C9E);

  static const CupertinoThemeData _lightTheme = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: brandAccent,
    primaryContrastingColor: CupertinoColors.white,
    // Opaque bar on Web skips expensive per-frame BackdropFilter blur passes
    // while keeping native iOS translucency on mobile.
    barBackgroundColor: kIsWeb ? Color(0xFFF9F9FB) : Color(0xF0F9F9FB),
    scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
  );

  static const CupertinoThemeData _darkTheme = CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: brandAccentDark,
    primaryContrastingColor: CupertinoColors.white,
    barBackgroundColor: kIsWeb ? Color(0xFF1C1C1E) : Color(0xF01C1C1E),
    scaffoldBackgroundColor: CupertinoColors.black,
  );

  static CupertinoThemeData lightTheme() => _lightTheme;

  static CupertinoThemeData darkTheme() => _darkTheme;

  static bool isDark(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark;

  static Color groupedBg(BuildContext context) =>
      CupertinoColors.systemGroupedBackground.resolveFrom(context);

  static Color cardBg(BuildContext context) =>
      CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);

  static Color barBg(BuildContext context) =>
      CupertinoTheme.of(context).barBackgroundColor;

  static Color tertiaryBg(BuildContext context) =>
      CupertinoColors.tertiarySystemFill.resolveFrom(context);

  static Color label(BuildContext context) =>
      CupertinoColors.label.resolveFrom(context);

  static Color secondaryLabel(BuildContext context) =>
      CupertinoColors.secondaryLabel.resolveFrom(context);

  static Color tertiaryLabel(BuildContext context) =>
      CupertinoColors.tertiaryLabel.resolveFrom(context);

  static Color separator(BuildContext context) =>
      CupertinoColors.separator.resolveFrom(context);

  static Color primary(BuildContext context) =>
      CupertinoTheme.of(context).primaryColor;

  /// Clean neutral iOS card decoration with subtle hairline border.
  static BoxDecoration cardDecoration(
    BuildContext context, {
    double radius = 16,
    Color? borderColor,
    double borderWidth = 0.5,
  }) {
    return BoxDecoration(
      color: cardBg(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? separator(context).withValues(alpha: 0.35),
        width: borderWidth,
      ),
    );
  }

  /// Neutral inset-grouped list section decoration.
  static BoxDecoration sectionDecoration(BuildContext context) => BoxDecoration(
    color: cardBg(context),
    borderRadius: BorderRadius.circular(12),
  );
}
