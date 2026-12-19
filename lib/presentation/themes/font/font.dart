import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';

/// Dayline typography styles in Space Grotesk.
class DaylineTypography {
  static const String family = 'Space Grotesk';

  static const TextStyle display = TextStyle(
    fontFamily: family,
    fontSize: 31,
    height: 39 / 31,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.7,
  );

  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.35,
  );

  static const TextStyle section = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 23 / 17,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.35,
  );

  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 19 / 14,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
  );
}

/// Builds the app's typography theme.
TextTheme textTheme() {
  const base = TextTheme(
    displayLarge: DaylineTypography.display,
    displayMedium: DaylineTypography.display,
    displaySmall: DaylineTypography.title,
    headlineLarge: DaylineTypography.title,
    headlineMedium: DaylineTypography.title,
    headlineSmall: DaylineTypography.title,
    titleLarge: DaylineTypography.title,
    titleMedium: DaylineTypography.section,
    titleSmall: DaylineTypography.label,
    bodyLarge: DaylineTypography.body,
    bodyMedium: DaylineTypography.body,
    bodySmall: DaylineTypography.meta,
    labelLarge: DaylineTypography.label,
    labelMedium: DaylineTypography.label,
    labelSmall: DaylineTypography.meta,
  );
  return base.apply(
    bodyColor: DaylineColors.text,
    displayColor: DaylineColors.text,
  );
}
