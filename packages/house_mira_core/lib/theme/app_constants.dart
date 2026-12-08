// 🎨 App Design System Constants
//
// This file contains all the design tokens used throughout your Flutter app.
// Generated with Flutter Theme Generator for consistency and maintainability.
//
// Usage examples:
// - Spacing: SizedBox(height: AppConstants.spacingMD)
// - Border Radius: BorderRadius.circular(AppConstants.radiusLG)
// - Animation: AnimationController(duration: AppConstants.durationNormal)

import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._(); // Private constructor to prevent instantiation

  // ═══════════════════════════════════════════════════════════════════════════
  // 📏 SPACING SYSTEM
  // ═══════════════════════════════════════════════════════════════════════════
  // The layout ladder is a 2px grid: every gap, padding and inset is an even
  // number of logical pixels (1px is reserved for hairlines). The named steps
  // below are the preferred rungs; intermediate rungs (6, 10, 12, 14, 18, 20,
  // 22, 26, 28, 40, 56, 64...) are legal layout values and are enforced by
  // `tool/check_design_tokens.py`.

  /// Extra small spacing (4px) - For tight layouts, borders
  static const double spacingXS = 4;

  /// Small spacing (8px) - For compact elements, form fields
  static const double spacingSM = 8;

  /// Medium spacing (16px) - For cards, buttons, general content
  static const double spacingMD = 16;

  /// Large spacing (24px) - For sections, major components
  static const double spacingLG = 24;

  /// Extra large spacing (32px) - For screen sections, headers
  static const double spacingXL = 32;

  /// Double extra large spacing (48px) - For major layout breaks
  static const double spacingXXL = 48;

  // ═══════════════════════════════════════════════════════════════════════════
  // 🔄 BORDER RADIUS SYSTEM
  // ═══════════════════════════════════════════════════════════════════════════
  // Consistent corner rounding for modern, cohesive design

  /// Extra small radius (4px) - For subtle rounding, checkboxes
  static const double radiusXS = 4;

  /// Small radius (8px) - For buttons, chips, form fields
  static const double radiusSM = 8;

  /// Medium radius (12px) - For cards, containers
  static const double radiusMD = 12;

  /// Large radius (16px) - For text fields, list tiles, small cards
  static const double radiusLG = 16;

  /// Sheet radius (20px) - For reminder cards, member cards, dense tiles
  static const double radiusSheet = 20;

  /// Extra large radius (24px) - For hero elements, bottom sheets, dialogs
  static const double radiusXL = 24;

  /// Pill radius (28px) - For primary call-to-action buttons and action pills
  static const double radiusPill = 28;

  /// Art radius (40px) - For illustration tiles and empty-state artwork only
  static const double radiusArt = 40;

  /// Full radius (9999px) - For circular elements, chips, avatars
  static const double radiusFull = 9999;

  // ═══════════════════════════════════════════════════════════════════════════
  // 🔲 BORDER WIDTH SYSTEM
  // ═══════════════════════════════════════════════════════════════════════════
  // Consistent border widths for outlines and dividers

  /// Thin border (1px) - For subtle outlines, dividers
  static const double borderWidthThin = 1;

  /// Medium border (2px) - For form fields, buttons
  static const double borderWidthMedium = 2;

  /// Thick border (4px) - For emphasis, focus states
  static const double borderWidthThick = 4;

  // ═══════════════════════════════════════════════════════════════════════════
  // 🏔️ ELEVATION SYSTEM
  // ═══════════════════════════════════════════════════════════════════════════
  // Material Design elevation levels for depth hierarchy

  /// No elevation (0dp) - For flat elements on background
  static const double elevationLevel0 = 0;

  /// Level 1 elevation (1dp) - For cards, buttons at rest
  static const double elevationLevel1 = 1;

  /// Level 2 elevation (3dp) - For raised buttons, switches
  static const double elevationLevel2 = 3;

  /// Level 3 elevation (6dp) - For floating action buttons
  static const double elevationLevel3 = 6;

  /// Level 4 elevation (8dp) - For navigation drawer, modal bottom sheets
  static const double elevationLevel4 = 8;

  /// Level 5 elevation (12dp) - For app bar, dialogs
  static const double elevationLevel5 = 12;

  // ═══════════════════════════════════════════════════════════════════════════
  // ⚡ ANIMATION SYSTEM
  // ═══════════════════════════════════════════════════════════════════════════
  // Consistent timing for smooth, professional animations

  /// Fast animation (150ms) - For micro-interactions, hover states
  static const Duration durationFast = Duration(milliseconds: 150);

  /// Normal animation (300ms) - For standard transitions, page changes
  static const Duration durationNormal = Duration(milliseconds: 300);

  /// Slow animation (500ms) - For complex animations, loading states
  static const Duration durationSlow = Duration(milliseconds: 500);

  // ═══════════════════════════════════════════════════════════════════════════
  // 📈 ANIMATION CURVES
  // ═══════════════════════════════════════════════════════════════════════════
  // Predefined curves for natural motion

  /// Default curve - Standard ease in/out for most animations
  static const Curve curveDefault = Curves.easeInOut;

  /// Emphasized curve - More dramatic easing for important transitions
  static const Curve curveEmphasized = Curves.easeInOutCubicEmphasized;

  /// Bounce curve - Playful bouncing effect for delightful interactions
  static const Curve curveBounce = Curves.bounceOut;

  /// Linear curve - Constant speed for loading indicators
  static const Curve curveLinear = Curves.linear;

  // ═══════════════════════════════════════════════════════════════════════════
  // 🎯 COMMON MEASUREMENTS
  // ═══════════════════════════════════════════════════════════════════════════
  // Frequently used measurements for consistent implementation

  /// Standard button height (48px) - Meets accessibility guidelines
  static const double buttonHeight = 48;

  /// Large button height (56px) - For prominent actions
  static const double buttonHeightLarge = 56;

  /// Small button height (40px) - For compact layouts
  static const double buttonHeightSmall = 40;

  /// Text field height (56px) - Standard Material Design height
  static const double textFieldHeight = 56;

  /// App bar height (56px) - Standard Material Design app bar
  static const double appBarHeight = 56;

  /// Tab bar height (48px) - Standard Material Design tab bar
  static const double tabBarHeight = 48;

  /// Bottom navigation height (80px) - With padding and content
  static const double bottomNavHeight = 80;

  /// FAB size (56px) - Standard floating action button
  static const double fabSize = 56;

  /// Large FAB size (64px) - Extended floating action button
  static const double fabSizeLarge = 64;

  /// Avatar size (40px) - Standard user avatar
  static const double avatarSize = 40;

  /// Large avatar size (64px) - Profile or prominent display
  static const double avatarSizeLarge = 64;

  // ═══════════════════════════════════════════════════════════════════════════
  // 📱 RESPONSIVE BREAKPOINTS
  // ═══════════════════════════════════════════════════════════════════════════
  // Screen size breakpoints for responsive design

  /// Mobile breakpoint (600px) - Phone screens
  /// Note: Breakpoints use raw logical pixels (not ScreenUtil-scaled) for
  /// correct responsive checks
  static const double breakpointMobile = 600;

  /// Tablet breakpoint (900px) - Tablet screens
  static const double breakpointTablet = 900;

  /// Desktop breakpoint (1200px) - Desktop screens
  static const double breakpointDesktop = 1200;

  // ═══════════════════════════════════════════════════════════════════════════
  // 🔤 TYPOGRAPHY SCALE
  // ═══════════════════════════════════════════════════════════════════════════
  // Font sizes following Material Design 3 type scale

  /// Display Large (57px) - Hero text, major headlines
  static const double fontSizeDisplayLarge = 57;

  /// Display Medium (45px) - Large headers
  static const double fontSizeDisplayMedium = 45;

  /// Display Small (36px) - Section headers
  static const double fontSizeDisplaySmall = 36;

  /// Headline Large (32px) - Page titles
  static const double fontSizeHeadlineLarge = 32;

  /// Headline Medium (28px) - Card titles
  static const double fontSizeHeadlineMedium = 28;

  /// Headline Small (24px) - List headers
  static const double fontSizeHeadlineSmall = 24;

  /// Title Large (22px) - App bar titles
  static const double fontSizeTitleLarge = 22;

  /// Title Medium (16px) - Button text, tab labels
  static const double fontSizeTitleMedium = 16;

  /// Title Small (14px) - List item titles
  static const double fontSizeTitleSmall = 14;

  /// Body Large (16px) - Prominent body text
  static const double fontSizeBodyLarge = 16;

  /// Body Medium (14px) - Standard body text
  static const double fontSizeBodyMedium = 14;

  /// Body Small (12px) - Supporting text
  static const double fontSizeBodySmall = 12;

  /// Label Large (14px) - Form labels
  static const double fontSizeLabelLarge = 14;

  /// Label Medium (12px) - Caption text
  static const double fontSizeLabelMedium = 12;

  /// Label Small (11px) - Small annotations
  static const double fontSizeLabelSmall = 11;

  /// Screen title (27px) - Outfit 700 page and hero titles
  static const double fontSizeScreenTitle = 27;

  /// Section title (20px) - Outfit 700 card and sheet titles
  static const double fontSizeSectionTitle = 20;

  /// Navigation label (10px) - the single size below `body-small`
  static const double fontSizeNavLabel = 10;

  /// Primary font family - Figtree, bundled with the app (see the app
  /// `pubspec.yaml` `flutter: fonts:` section)
  static const String fontFamily = 'Figtree';

  /// Display font family - Outfit, bundled with the app. Only for headings
  /// (`screen-title`, `section-title`) and the wordmark.
  static const String fontFamilyDisplay = 'Outfit';

  // ═══════════════════════════════════════════════════════════════════════════
  // 🎨 HELPER METHODS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Get responsive padding based on screen width
  static EdgeInsets getResponsivePadding(double screenWidth) {
    if (screenWidth >= breakpointDesktop) {
      return const EdgeInsets.all(spacingXXL);
    } else if (screenWidth >= breakpointTablet) {
      return const EdgeInsets.all(spacingXL);
    } else {
      return const EdgeInsets.all(spacingMD);
    }
  }

  /// Get responsive text size multiplier
  static double getTextSizeMultiplier(double screenWidth) {
    if (screenWidth >= breakpointDesktop) {
      return 1.1; // 10% larger on desktop
    } else if (screenWidth >= breakpointTablet) {
      return 1.05; // 5% larger on tablet
    } else {
      return 1; // Standard size on mobile
    }
  }

  /// Check if screen is mobile size
  static bool isMobile(double screenWidth) => screenWidth < breakpointMobile;

  /// Check if screen is tablet size
  static bool isTablet(double screenWidth) =>
      screenWidth >= breakpointMobile && screenWidth < breakpointDesktop;

  /// Check if screen is desktop size
  static bool isDesktop(double screenWidth) => screenWidth >= breakpointDesktop;
}
