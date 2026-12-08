import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

/// AppTheme provides light and dark theme configurations with Material 3
/// support
/// Generated with Flutter Theme Generator - Clean, modular, and maintainable
///
/// Features:
/// ✅ Uses AppConstants for consistent design tokens
/// ✅ Modular structure with separate theme components
/// ✅ Material 3 compliant color schemes
/// ✅ Support for 6 contrast modes (light, dark, medium/high contrast
/// variants)
/// ✅ Production-ready with proper type declarations
class AppTheme {
  AppTheme._(); // Private constructor to prevent instantiation

  // ═══════════════════════════════════════════════════════════════════
  // 🎨 PUBLIC THEME GETTERS
  // ═══════════════════════════════════════════════════════════════════

  /// Light theme configuration
  static ThemeData get lightTheme => theme(lightScheme());

  /// Dark theme configuration
  static ThemeData get darkTheme => theme(darkScheme());

  /// Light medium contrast theme
  static ThemeData get lightMediumContrast =>
      theme(lightMediumContrastScheme());

  /// Light high contrast theme
  static ThemeData get lightHighContrast => theme(lightHighContrastScheme());

  /// Dark medium contrast theme
  static ThemeData get darkMediumContrast => theme(darkMediumContrastScheme());

  /// Dark high contrast theme
  static ThemeData get darkHighContrast => theme(darkHighContrastScheme());

  // ═══════════════════════════════════════════════════════════════════
  // 🌈 COLOR SCHEMES - Material 3 compliant
  // ═══════════════════════════════════════════════════════════════════

  /// Light color scheme.
  ///
  /// Mirrors `SandPalette` (see `DESIGN.md`): the Material scheme exists so
  /// framework widgets inherit the sand identity instead of Material's
  /// baseline purple/gold. Screens still paint `sand50` themselves.
  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: SandPalette.sand500,
      surfaceTint: SandPalette.sand500,
      onPrimary: SandPalette.surface,
      primaryContainer: SandPalette.sand100,
      onPrimaryContainer: SandPalette.sand700,
      secondary: SandPalette.sand600,
      onSecondary: SandPalette.sand50,
      secondaryContainer: SandPalette.sand100,
      onSecondaryContainer: SandPalette.sand600,
      tertiary: SandPalette.sand700,
      onTertiary: SandPalette.sand50,
      tertiaryContainer: SandPalette.sand200,
      onTertiaryContainer: SandPalette.sand700,
      error: StatusColors.error,
      onError: SandPalette.surface,
      errorContainer: StatusColors.errorContainer,
      onErrorContainer: StatusColors.onErrorContainer,
      surface: SandPalette.surface,
      onSurface: SandPalette.sand700,
      onSurfaceVariant: SandPalette.sand600,
      outline: SandPalette.sand400,
      outlineVariant: SandPalette.sand200,
      shadow: SandPalette.sand600,
      scrim: SandPalette.scrim,
      inverseSurface: SandPalette.sand700,
      onInverseSurface: SandPalette.sand50,
      inversePrimary: SandPalette.sand300,
      primaryFixed: SandPalette.sand50,
      onPrimaryFixed: SandPalette.sand700,
      primaryFixedDim: SandPalette.sand100,
      onPrimaryFixedVariant: SandPalette.sand600,
      secondaryFixed: SandPalette.sand50,
      onSecondaryFixed: SandPalette.sand700,
      secondaryFixedDim: SandPalette.sand100,
      onSecondaryFixedVariant: SandPalette.sand600,
      tertiaryFixed: SandPalette.sand200,
      onTertiaryFixed: SandPalette.sand700,
      tertiaryFixedDim: SandPalette.sand300,
      onTertiaryFixedVariant: SandPalette.sand600,
      surfaceDim: SandPalette.sand100,
      surfaceBright: SandPalette.surface,
      surfaceContainerLowest: SandPalette.surface,
      surfaceContainerLow: SandPalette.sand50,
      surfaceContainer: SandPalette.sand50,
      surfaceContainerHigh: SandPalette.sand100,
      surfaceContainerHighest: SandPalette.sand200,
    );
  }

  /// Dark color scheme.
  ///
  /// Not wired into `MaterialApp` (the product is light-first by design, see
  /// `DESIGN.md`), but kept warm and sand-derived so a future dark mode cannot
  /// start from stale gold values.
  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: SandPalette.sand300,
      surfaceTint: SandPalette.sand300,
      onPrimary: SandPalette.sand700,
      primaryContainer: SandPalette.sand600,
      onPrimaryContainer: SandPalette.sand50,
      secondary: SandPalette.sand300,
      onSecondary: SandPalette.sand700,
      secondaryContainer: SandPalette.sand600,
      onSecondaryContainer: SandPalette.sand50,
      tertiary: SandPalette.sand300,
      onTertiary: SandPalette.sand700,
      tertiaryContainer: SandPalette.sand700,
      onTertiaryContainer: SandPalette.sand50,
      error: StatusColors.errorDark,
      onError: SandPalette.sand700,
      errorContainer: StatusColors.onErrorContainer,
      onErrorContainer: SandPalette.surface,
      surface: SandPalette.night900,
      onSurface: SandPalette.sand100,
      onSurfaceVariant: SandPalette.sand300,
      outline: SandPalette.sand400,
      outlineVariant: SandPalette.sand600,
      shadow: SandPalette.scrim,
      scrim: SandPalette.scrim,
      inverseSurface: SandPalette.sand100,
      onInverseSurface: SandPalette.sand700,
      inversePrimary: SandPalette.sand500,
      primaryFixed: SandPalette.sand50,
      onPrimaryFixed: SandPalette.sand700,
      primaryFixedDim: SandPalette.sand100,
      onPrimaryFixedVariant: SandPalette.sand600,
      secondaryFixed: SandPalette.sand50,
      onSecondaryFixed: SandPalette.sand700,
      secondaryFixedDim: SandPalette.sand100,
      onSecondaryFixedVariant: SandPalette.sand600,
      tertiaryFixed: SandPalette.sand200,
      onTertiaryFixed: SandPalette.sand700,
      tertiaryFixedDim: SandPalette.sand300,
      onTertiaryFixedVariant: SandPalette.sand600,
      surfaceDim: SandPalette.night900,
      surfaceBright: SandPalette.night500,
      surfaceContainerLowest: SandPalette.night950,
      surfaceContainerLow: SandPalette.night800,
      surfaceContainer: SandPalette.night700,
      surfaceContainerHigh: SandPalette.night600,
      surfaceContainerHighest: SandPalette.night500,
    );
  }

  /// Light medium contrast color scheme
  static ColorScheme lightMediumContrastScheme() {
    return lightScheme().copyWith(
      primary: SandPalette.sand600,
      surface: SandPalette.sand50,
    );
  }

  /// Light high contrast color scheme
  static ColorScheme lightHighContrastScheme() {
    return lightScheme().copyWith(
      primary: SandPalette.sand700,
      surface: SandPalette.sand50,
      outline: SandPalette.scrim,
    );
  }

  /// Dark medium contrast color scheme
  static ColorScheme darkMediumContrastScheme() {
    return darkScheme().copyWith(
      primary: SandPalette.sand200,
      surface: SandPalette.night900,
    );
  }

  /// Dark high contrast color scheme
  static ColorScheme darkHighContrastScheme() {
    return darkScheme().copyWith(
      primary: SandPalette.sand100,
      surface: SandPalette.night800,
      outline: SandPalette.surface,
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 🎯 MAIN THEME BUILDER - Clean and modular structure
  // ═══════════════════════════════════════════════════════════════════

  /// Main theme function that combines all theme components
  /// Uses clean, modular structure with proper AppConstants integration
  static ThemeData theme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      textTheme: _textTheme,
      appBarTheme: colorScheme.brightness == Brightness.light
          ? _lightAppBarTheme
          : _darkAppBarTheme,
      elevatedButtonTheme: elevatedButtonTheme(colorScheme),
      filledButtonTheme: filledButtonTheme(colorScheme),
      textButtonTheme: textButtonTheme(colorScheme),
      outlinedButtonTheme: outlinedButtonTheme(colorScheme),
      iconButtonTheme: iconButtonTheme(colorScheme),
      inputDecorationTheme: _inputDecorationTheme,
      cardTheme: _cardTheme,
      chipTheme: _chipTheme,
      progressIndicatorTheme: _progressIndicatorTheme,
      dividerTheme: _dividerTheme,
      bottomNavigationBarTheme: _bottomNavigationBarTheme,
      tabBarTheme: _tabBarTheme,
      switchTheme: switchTheme(colorScheme),
      checkboxTheme: _checkboxTheme,
      radioTheme: _radioTheme,
      sliderTheme: _sliderTheme,
      // Screens, dialogs and sheets sit on the sand page, not on pure white.
      scaffoldBackgroundColor: SandPalette.sand50,
      canvasColor: SandPalette.sand50,
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 🎨 THEME COMPONENTS - All using AppConstants for consistency
  // ═══════════════════════════════════════════════════════════════════

  /// Text theme using AppConstants for consistent font sizes with Figtree
  /// font family.
  ///
  /// The family is declared in the app `pubspec.yaml` (`flutter: fonts:`), so
  /// the font files ship inside the bundle: rendering never depends on a
  /// network download and release builds cannot fail on a missing font.
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeDisplayLarge,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      height: 1.12,
    ),
    displayMedium: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeDisplayMedium,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.16,
    ),
    displaySmall: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeDisplaySmall,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.22,
    ),
    headlineLarge: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeHeadlineLarge,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.25,
    ),
    headlineMedium: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeHeadlineMedium,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.29,
    ),
    headlineSmall: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeHeadlineSmall,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.33,
    ),
    titleLarge: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeTitleLarge,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.27,
    ),
    titleMedium: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeTitleMedium,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      height: 1.50,
    ),
    titleSmall: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeTitleSmall,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    labelLarge: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeLabelLarge,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    labelMedium: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeLabelMedium,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.33,
    ),
    labelSmall: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeLabelSmall,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.45,
    ),
    bodyLarge: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeBodyLarge,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.15,
      height: 1.50,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeBodyMedium,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: AppConstants.fontSizeBodySmall,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.33,
    ),
  );

  /// Elevated button theme - M3 compliant with WidgetStateProperty
  static ElevatedButtonThemeData elevatedButtonTheme(ColorScheme colorScheme) =>
      ElevatedButtonThemeData(
        style: ButtonStyle(
          elevation: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return 0;
            }
            if (states.contains(WidgetState.hovered)) {
              return AppConstants.elevationLevel3;
            }
            if (states.contains(WidgetState.pressed)) {
              return AppConstants.elevationLevel1;
            }
            return AppConstants.elevationLevel2;
          }),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingLG,
              vertical: AppConstants.spacingMD,
            ),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand200;
            }
            return SandPalette.sand500;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand600;
            }
            return colorScheme.onPrimary;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return colorScheme.onPrimary.withValues(alpha: 0.1);
            }
            if (states.contains(WidgetState.hovered)) {
              return colorScheme.onPrimary.withValues(alpha: 0.08);
            }
            if (states.contains(WidgetState.focused)) {
              return colorScheme.onPrimary.withValues(alpha: 0.1);
            }
            return null;
          }),
          shadowColor: WidgetStateProperty.all(SandPalette.shadowSoft),
        ),
      );

  /// Filled button theme - M3 compliant with WidgetStateProperty
  static FilledButtonThemeData filledButtonTheme(ColorScheme colorScheme) =>
      FilledButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingLG,
              vertical: AppConstants.spacingMD,
            ),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand200;
            }
            return colorScheme.secondaryContainer;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand600;
            }
            return colorScheme.onSecondaryContainer;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return colorScheme.onSecondaryContainer.withValues(alpha: 0.1);
            }
            if (states.contains(WidgetState.hovered)) {
              return colorScheme.onSecondaryContainer.withValues(alpha: 0.08);
            }
            return null;
          }),
        ),
      );

  /// Text button theme - M3 compliant with WidgetStateProperty
  static TextButtonThemeData textButtonTheme(ColorScheme colorScheme) =>
      TextButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingLG,
              vertical: AppConstants.spacingMD,
            ),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
          ),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand600;
            }
            return SandPalette.sand500;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return SandPalette.sand500;
            }
            if (states.contains(WidgetState.hovered)) {
              return SandPalette.sand500;
            }
            if (states.contains(WidgetState.focused)) {
              return SandPalette.sand500;
            }
            return null;
          }),
        ),
      );

  /// Outlined button theme - M3 compliant with WidgetStateProperty
  static OutlinedButtonThemeData outlinedButtonTheme(ColorScheme colorScheme) =>
      OutlinedButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingLG,
              vertical: AppConstants.spacingMD,
            ),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return const BorderSide(
                color: SandPalette.sand200,
              );
            }
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(color: SandPalette.sand500);
            }
            return const BorderSide(color: SandPalette.sand400);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand600;
            }
            return SandPalette.sand500;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return SandPalette.sand500;
            }
            if (states.contains(WidgetState.hovered)) {
              return SandPalette.sand500;
            }
            return null;
          }),
        ),
      );

  /// Icon button theme - M3 compliant with WidgetStateProperty
  static IconButtonThemeData iconButtonTheme(ColorScheme colorScheme) =>
      IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SandPalette.sand600;
            }
            return SandPalette.sand600;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return SandPalette.sand600;
            }
            if (states.contains(WidgetState.hovered)) {
              return SandPalette.sand600;
            }
            return null;
          }),
        ),
      );

  /// Input decoration theme
  static final InputDecorationTheme _inputDecorationTheme =
      InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingMD,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
      );

  /// App bar theme for light mode
  static const AppBarTheme _lightAppBarTheme = AppBarTheme(
    elevation: AppConstants.elevationLevel1,
    centerTitle: false,
    titleSpacing: AppConstants.spacingMD,
    scrolledUnderElevation: AppConstants.elevationLevel1,
  );

  /// App bar theme for dark mode
  static const AppBarTheme _darkAppBarTheme = AppBarTheme(
    elevation: AppConstants.elevationLevel1,
    centerTitle: false,
    titleSpacing: AppConstants.spacingMD,
    scrolledUnderElevation: AppConstants.elevationLevel1,
  );

  /// Card theme
  static final CardThemeData _cardTheme = CardThemeData(
    elevation: AppConstants.elevationLevel1,
    margin: const EdgeInsets.all(AppConstants.spacingSM),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusLG),
    ),
  );

  /// Chip theme
  static final ChipThemeData _chipTheme = ChipThemeData(
    padding: const EdgeInsets.symmetric(
      horizontal: AppConstants.spacingMD,
      vertical: AppConstants.spacingSM,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusFull),
    ),
  );

  /// Progress indicator theme
  static const ProgressIndicatorThemeData _progressIndicatorTheme =
      ProgressIndicatorThemeData();

  /// Divider theme
  static const DividerThemeData _dividerTheme = DividerThemeData(
    thickness: AppConstants.borderWidthThin,
    space: AppConstants.spacingMD,
  );

  /// Bottom navigation bar theme
  static const BottomNavigationBarThemeData _bottomNavigationBarTheme =
      BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontFamily: AppConstants.fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: AppConstants.fontSizeBodySmall,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: AppConstants.fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: AppConstants.fontSizeBodySmall,
        ),
      );

  /// Tab bar theme
  static const TabBarThemeData _tabBarTheme = TabBarThemeData(
    labelPadding: EdgeInsets.symmetric(
      horizontal: AppConstants.spacingMD,
      vertical: AppConstants.spacingSM,
    ),
  );

  /// Switch theme - uses colorScheme from theme() parameter
  static SwitchThemeData switchTheme(ColorScheme colorScheme) =>
      SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return SandPalette.sand500;
          }
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer;
          }
          return null;
        }),
      );

  /// Checkbox theme
  static final CheckboxThemeData _checkboxTheme = CheckboxThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusXS),
    ),
  );

  /// Radio theme
  static const RadioThemeData _radioTheme = RadioThemeData();

  /// Slider theme
  static const SliderThemeData _sliderTheme = SliderThemeData();
}

/// Custom theme colors extension for additional brand colors
extension CustomColors on ColorScheme {
  /// Success color for positive actions and states
  Color get success => StatusColors.success;

  /// Warning color for caution states
  Color get warning => StatusColors.warning;

  /// Info color for informational states
  Color get info => StatusColors.info;
}
