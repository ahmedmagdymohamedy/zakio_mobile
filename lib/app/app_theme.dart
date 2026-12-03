import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zakio/core/resources/app_colors.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/core/resources/app_fonts.dart';

/// The app's whole look, light and dark — **the one place it is decided**
/// (`.ai/rules/design_guidelines.md`). Widgets and screens never pick a
/// colour: they read `Theme.of(context)` and `context.appColors`.
abstract final class AppTheme {
  /// Light by default; dark when the phone is in dark mode. Set
  /// `ThemeMode.light` here to force light everywhere.
  static const ThemeMode mode = ThemeMode.system;

  static ThemeData light(BuildContext context) => _build(context, AppThemeColors.light, Brightness.light);

  static ThemeData dark(BuildContext context) => _build(context, AppThemeColors.dark, Brightness.dark);

  /// Status-bar and navigation-bar icons that read on the theme's background
  /// — applied on every screen, with or without an app bar.
  static SystemUiOverlayStyle systemUiOverlayStyle(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: AppColors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: brightness,
      systemNavigationBarColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );
  }

  static ThemeData _build(BuildContext context, AppThemeColors c, Brightness brightness) {
    final String bodyFont = AppFonts.bodyFont(context);
    final String titlesFont = AppFonts.titlesFont(context);
    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderSide: BorderSide(color: c.border, width: AppDimens.borderWidth),
      borderRadius: BorderRadius.circular(AppDimens.radius),
    );
    final Typography typography = Typography.material2021();

    return ThemeData(
      brightness: brightness,
      colorScheme: _colorScheme(c, brightness),
      extensions: [c],
      fontFamily: bodyFont,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      primaryColor: c.primaryFace,
      disabledColor: c.disabledFace,
      dividerColor: c.border,
      // Taps answer through ClickableWidget (press + haptic), not ink ripples.
      splashFactory: NoSplash.splashFactory,
      splashColor: AppColors.transparent,
      highlightColor: AppColors.transparent,

      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: c.textPrimary,
        systemOverlayStyle: systemUiOverlayStyle(brightness),
        titleTextStyle: TextStyle(color: c.textPrimary, fontSize: 18, fontFamily: AppFonts.headersFont(context), fontWeight: FontWeight.w700),
      ),

      textTheme: (brightness == Brightness.dark ? typography.white : typography.black).apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
        fontFamily: bodyFont,
      ),
      iconTheme: IconThemeData(color: c.textPrimary),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primaryFace),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primaryFace,
        selectionColor: c.primaryFace.withValues(alpha: 0.3),
        selectionHandleColor: c.primaryFace,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: c.textMuted, fontSize: 15),
        labelStyle: TextStyle(color: c.textSecondary),
        errorStyle: TextStyle(color: c.error),
        enabledBorder: inputBorder,
        disabledBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.disabledFace, width: AppDimens.borderWidth),
        ),
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.primaryFace, width: AppDimens.borderWidth),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.error, width: AppDimens.borderWidth),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: c.error, width: AppDimens.borderWidth),
        ),
        suffixIconColor: c.textSecondary,
        prefixIconColor: c.textSecondary,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: AppColors.transparent,
        barrierColor: c.scrim,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppDimens.sheetRadius))),
        titleTextStyle: TextStyle(color: c.textPrimary, fontSize: 20, fontWeight: FontWeight.w700, fontFamily: titlesFont),
        contentTextStyle: TextStyle(color: c.textSecondary, fontSize: 15, fontFamily: bodyFont),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        modalBarrierColor: c.scrim,
        surfaceTintColor: AppColors.transparent,
        showDragHandle: false,
      ),

      // Plain text links only (skip, terms, not now). Every real button is AppButton.
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all<Color>(c.link),
          overlayColor: WidgetStateProperty.all<Color>(AppColors.transparent),
          textStyle: WidgetStateProperty.all<TextStyle>(TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: titlesFont)),
        ),
      ),
    );
  }

  static ColorScheme _colorScheme(AppThemeColors c, Brightness brightness) => ColorScheme(
    brightness: brightness,
    primary: c.primaryFace,
    onPrimary: c.onPrimary,
    secondary: c.link,
    onSecondary: c.surface,
    tertiary: c.reward,
    onTertiary: c.textPrimary,
    error: c.error,
    onError: c.surface,
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.background,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceRaised,
    outline: c.border,
    outlineVariant: c.surfaceRaised,
    scrim: c.scrim,
    surfaceTint: AppColors.transparent,
  );
}

/// The colours a widget may use, by meaning — one set for the light theme,
/// one for the dark. Read them with `context.appColors`; they travel inside
/// the theme, so a widget always matches the mode the app is in.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primaryFace,
    required this.primaryLip,
    required this.onPrimary,
    required this.secondaryFace,
    required this.secondaryLip,
    required this.secondaryBorder,
    required this.onSecondary,
    required this.disabledFace,
    required this.disabledLip,
    required this.onDisabled,
    required this.lip,
    required this.link,
    required this.success,
    required this.error,
    required this.reward,
    required this.info,
    required this.scrim,
    required this.mascotShadow,
    required this.mascotGlow,
    required this.logo,
  });

  /// Surfaces, back to front: the screen, cards / sheets / dialogs, a card on
  /// a card or a toast, and outlines.
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color border;

  /// Content, supporting text, hints and disabled labels.
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  /// The main action (purple on the brand purple's lip), the quiet second
  /// action (an outlined key) and a button that can't be pressed yet.
  final Color primaryFace;
  final Color primaryLip;
  final Color onPrimary;
  final Color secondaryFace;
  final Color secondaryLip;
  final Color secondaryBorder;
  final Color onSecondary;
  final Color disabledFace;
  final Color disabledLip;
  final Color onDisabled;

  /// The lip under any clickable surface that doesn't bring its own.
  final Color lip;

  /// Text links; correct / done; wrong / errors / destructive; rewards (a
  /// fill, never text); hints. `success` is not in the brand guideline (to
  /// confirm with the owner).
  final Color link;
  final Color success;
  final Color error;
  final Color reward;
  final Color info;

  /// Behind dialogs and sheets.
  final Color scrim;

  /// Zakio's floor shadow and soft back-light on this background.
  final Color mascotShadow;
  final Color mascotGlow;

  /// The ZAKIO wordmark: the brand purple on light, the white logo's soft
  /// white on dark (the brand purple would vanish on the night).
  final Color logo;

  static const AppThemeColors light = AppThemeColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceRaised: AppColors.lightSurfaceRaised,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    primaryFace: AppColors.primary,
    primaryLip: AppColors.brandPurple,
    onPrimary: AppColors.onPrimary,
    secondaryFace: AppColors.lightSurface,
    secondaryLip: AppColors.lightBorder,
    secondaryBorder: AppColors.lightBorder,
    onSecondary: AppColors.lightTextPrimary,
    disabledFace: AppColors.lightDisabled,
    disabledLip: AppColors.lightDisabledLip,
    onDisabled: AppColors.lightOnDisabled,
    lip: AppColors.lightLip,
    link: AppColors.brandPurple,
    success: AppColors.lightSuccess,
    error: AppColors.lightError,
    reward: AppColors.brandGold,
    info: AppColors.lightInfo,
    scrim: AppColors.lightScrim,
    mascotShadow: AppColors.lightMascotShadow,
    mascotGlow: AppColors.transparent,
    logo: AppColors.brandPurple,
  );

  static const AppThemeColors dark = AppThemeColors(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceRaised: AppColors.darkSurfaceRaised,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    primaryFace: AppColors.primary,
    primaryLip: AppColors.brandPurple,
    onPrimary: AppColors.onPrimary,
    secondaryFace: AppColors.darkSurface,
    secondaryLip: AppColors.darkBorder,
    secondaryBorder: AppColors.darkBorder,
    onSecondary: AppColors.darkTextPrimary,
    disabledFace: AppColors.darkDisabled,
    disabledLip: AppColors.darkDisabledLip,
    onDisabled: AppColors.darkTextMuted,
    lip: AppColors.darkLip,
    link: AppColors.brandLavender,
    success: AppColors.darkSuccess,
    error: AppColors.brandCoral,
    reward: AppColors.brandGold,
    info: AppColors.brandBlue,
    scrim: AppColors.darkScrim,
    mascotShadow: AppColors.darkMascotShadow,
    mascotGlow: AppColors.darkMascotGlow,
    logo: AppColors.darkTextPrimary,
  );

  @override
  AppThemeColors copyWith() => this;

  /// Fades every colour when the theme changes (light ↔ dark), like the rest
  /// of the theme.
  @override
  AppThemeColors lerp(covariant AppThemeColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppThemeColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      border: mix(border, other.border),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      primaryFace: mix(primaryFace, other.primaryFace),
      primaryLip: mix(primaryLip, other.primaryLip),
      onPrimary: mix(onPrimary, other.onPrimary),
      secondaryFace: mix(secondaryFace, other.secondaryFace),
      secondaryLip: mix(secondaryLip, other.secondaryLip),
      secondaryBorder: mix(secondaryBorder, other.secondaryBorder),
      onSecondary: mix(onSecondary, other.onSecondary),
      disabledFace: mix(disabledFace, other.disabledFace),
      disabledLip: mix(disabledLip, other.disabledLip),
      onDisabled: mix(onDisabled, other.onDisabled),
      lip: mix(lip, other.lip),
      link: mix(link, other.link),
      success: mix(success, other.success),
      error: mix(error, other.error),
      reward: mix(reward, other.reward),
      info: mix(info, other.info),
      scrim: mix(scrim, other.scrim),
      mascotShadow: mix(mascotShadow, other.mascotShadow),
      mascotGlow: mix(mascotGlow, other.mascotGlow),
      logo: mix(logo, other.logo),
    );
  }
}
