import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

/// Builds the shared Dayline Material theme from design tokens.
ThemeData themeData() {
  const colorScheme = ColorScheme.light(
    primary: DaylineColors.primary,
    onPrimary: DaylineColors.surface,
    secondary: DaylineColors.accent,
    onSecondary: DaylineColors.surface,
    error: DaylineColors.overdue,
    onError: DaylineColors.surface,
    surface: DaylineColors.surface,
    onSurface: DaylineColors.text,
    outline: DaylineColors.border,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DaylineColors.canvas,
    canvasColor: DaylineColors.canvas,
    cardColor: DaylineColors.surface,
    dividerColor: DaylineColors.border,
    fontFamily: DaylineTypography.family,
    textTheme: textTheme(),
    iconTheme: const IconThemeData(color: DaylineColors.text, size: 24),
    appBarTheme: AppBarTheme(
      backgroundColor: DaylineColors.canvas,
      foregroundColor: DaylineColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 56,
      titleTextStyle: DaylineTypography.section.copyWith(
        color: DaylineColors.text,
      ),
      iconTheme: const IconThemeData(color: DaylineColors.text, size: 24),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DaylineColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      hintStyle: DaylineTypography.body.copyWith(color: DaylineColors.muted),
      errorStyle: DaylineTypography.meta.copyWith(color: DaylineColors.overdue),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.field),
        borderSide: const BorderSide(color: DaylineColors.inkLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.field),
        borderSide: const BorderSide(color: DaylineColors.inkLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.field),
        borderSide: const BorderSide(color: DaylineColors.accent, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.field),
        borderSide: const BorderSide(color: DaylineColors.border),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.field),
        borderSide: const BorderSide(color: DaylineColors.overdue),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.field),
        borderSide: const BorderSide(color: DaylineColors.overdue, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DaylineColors.heading,
        foregroundColor: DaylineColors.surface,
        disabledBackgroundColor: DaylineColors.border,
        disabledForegroundColor: DaylineColors.muted,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: DaylineTypography.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.button),
          side: const BorderSide(color: DaylineColors.primary, width: 1.25),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DaylineColors.heading,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: DaylineTypography.label,
        side: const BorderSide(color: DaylineColors.inkLine, width: 1.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.button),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DaylineColors.primary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: DaylineTypography.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.chip),
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: DaylineColors.accent,
      foregroundColor: DaylineColors.surface,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(DaylineRadius.fab)),
        side: BorderSide(color: DaylineColors.heading, width: 1.5),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DaylineColors.surface,
      modalBackgroundColor: DaylineColors.surface,
      modalBarrierColor: DaylineColors.scrim,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 8,
      showDragHandle: false,
      shape: RoundedRectangleBorder(borderRadius: DaylineRadius.sheetTop),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DaylineColors.text,
      contentTextStyle: DaylineTypography.body.copyWith(
        color: DaylineColors.surface,
      ),
      actionTextColor: DaylineColors.selectedTint,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.snackbar),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DaylineColors.surface,
      surfaceTintColor: Colors.transparent,
      barrierColor: DaylineColors.scrim,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: DaylineTypography.title.copyWith(
        color: DaylineColors.heading,
      ),
      contentTextStyle: DaylineTypography.body.copyWith(
        color: DaylineColors.text,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      checkColor: const WidgetStatePropertyAll(DaylineColors.surface),
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (states) => states.contains(WidgetState.selected)
            ? DaylineColors.success
            : Colors.transparent,
      ),
      side: const BorderSide(color: DaylineColors.inkLine, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.chip),
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (states) => states.contains(WidgetState.selected)
            ? DaylineColors.primary
            : DaylineColors.inkLine,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
    dividerTheme: const DividerThemeData(
      color: DaylineColors.border,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: DaylineColors.accent,
    ),
  );
}
