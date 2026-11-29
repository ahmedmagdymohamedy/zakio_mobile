import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zakio/core/resources/app_colors.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/core/resources/app_fonts.dart';

/// Light status-bar and navigation-bar icons on the dark background — on every
/// screen, with or without an app bar.
const SystemUiOverlayStyle appSystemUiOverlayStyle = SystemUiOverlayStyle(
  statusBarColor: AppColors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.background,
  systemNavigationBarIconBrightness: Brightness.light,
);

const ColorScheme _colorScheme = ColorScheme.dark(
  primary: AppColors.primary,
  onPrimary: AppColors.textPrimary,
  secondary: AppColors.brandLavender,
  onSecondary: AppColors.background,
  tertiary: AppColors.reward,
  onTertiary: AppColors.background,
  error: AppColors.error,
  onError: AppColors.background,
  surface: AppColors.surface,
  onSurface: AppColors.textPrimary,
  onSurfaceVariant: AppColors.textSecondary,
  surfaceContainerLowest: AppColors.background,
  surfaceContainerLow: AppColors.surface,
  surfaceContainer: AppColors.surface,
  surfaceContainerHigh: AppColors.surfaceRaised,
  surfaceContainerHighest: AppColors.surfaceRaised,
  outline: AppColors.border,
  outlineVariant: AppColors.surfaceRaised,
  scrim: AppColors.scrim,
  surfaceTint: AppColors.transparent,
);

/// The app's one theme. Zakio is dark-only (`.ai/rules/design_guidelines.md`):
/// there is no light theme to fall back to.
ThemeData getAppTheme(BuildContext context) {
  final String bodyFont = AppFonts.bodyFont(context);
  final String titlesFont = AppFonts.titlesFont(context);
  final OutlineInputBorder inputBorder = OutlineInputBorder(
    borderSide: const BorderSide(color: AppColors.border, width: AppDimens.borderWidth),
    borderRadius: BorderRadius.circular(AppDimens.radius),
  );
  const RoundedRectangleBorder sheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppDimens.sheetRadius)),
  );

  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: _colorScheme,
    fontFamily: bodyFont,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    primaryColor: AppColors.primary,
    disabledColor: AppColors.disabled,
    dividerColor: AppColors.border,
    // Taps answer through ClickableWidget (press + haptic), not ink ripples.
    splashFactory: NoSplash.splashFactory,
    splashColor: AppColors.transparent,
    highlightColor: AppColors.transparent,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
      systemOverlayStyle: appSystemUiOverlayStyle,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontFamily: AppFonts.headersFont(context),
        fontWeight: FontWeight.w700,
      ),
    ),

    textTheme: Typography.material2021().white.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
      fontFamily: bodyFont,
    ),
    iconTheme: const IconThemeData(color: AppColors.textPrimary),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),

    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.primary.withValues(alpha: 0.4),
      selectionHandleColor: AppColors.primary,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      errorStyle: const TextStyle(color: AppColors.error),
      enabledBorder: inputBorder,
      disabledBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.disabled, width: AppDimens.borderWidth),
      ),
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: AppDimens.borderWidth),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.error, width: AppDimens.borderWidth),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.error, width: AppDimens.borderWidth),
      ),
      suffixIconColor: AppColors.textSecondary,
      prefixIconColor: AppColors.textSecondary,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      shape: sheetShape,
      titleTextStyle: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700, fontFamily: titlesFont),
      contentTextStyle: TextStyle(color: AppColors.textSecondary, fontSize: 15, fontFamily: bodyFont),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      modalBackgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      showDragHandle: false,
    ),

    // Plain text links only (skip, terms, not now). Every real button is AppButton.
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all<Color>(AppColors.brandLavender),
        overlayColor: WidgetStateProperty.all<Color>(AppColors.transparent),
        textStyle: WidgetStateProperty.all<TextStyle>(TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: titlesFont)),
      ),
    ),
  );
}
