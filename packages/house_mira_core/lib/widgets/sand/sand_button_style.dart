import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

/// Primary call-to-action style for Material buttons.
///
/// Use this when a button needs an `icon` constructor or a custom `child` and
/// therefore cannot be a [SandPrimaryButton]: sand500 fill, white label, 28px
/// pill, no elevation (see `DESIGN.md` → Components → Primary button).
ButtonStyle sandPrimaryButtonStyle({
  double radius = AppConstants.radiusPill,
  EdgeInsetsGeometry? padding,
  Size? minimumSize,
  Color backgroundColor = SandPalette.sand500,
  Color foregroundColor = SandPalette.surface,
}) {
  return ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(backgroundColor),
    foregroundColor: WidgetStatePropertyAll(foregroundColor),
    overlayColor: WidgetStatePropertyAll(
      foregroundColor.withValues(alpha: 0.1),
    ),
    elevation: const WidgetStatePropertyAll(0),
    padding: padding == null ? null : WidgetStatePropertyAll(padding),
    minimumSize: minimumSize == null
        ? null
        : WidgetStatePropertyAll(minimumSize),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

/// Secondary action that sits on a sand or white surface.
///
/// White fill with a sand600 label, so it reads as the quieter sibling of
/// [sandPrimaryButtonStyle] without introducing a second accent.
ButtonStyle sandSecondaryButtonStyle({
  double radius = AppConstants.radiusLG,
  EdgeInsetsGeometry? padding,
  Size? minimumSize,
}) {
  return ButtonStyle(
    backgroundColor: const WidgetStatePropertyAll(SandPalette.surface),
    foregroundColor: const WidgetStatePropertyAll(SandPalette.sand600),
    overlayColor: WidgetStatePropertyAll(
      SandPalette.sand500.withValues(alpha: 0.1),
    ),
    elevation: const WidgetStatePropertyAll(0),
    padding: padding == null ? null : WidgetStatePropertyAll(padding),
    minimumSize: minimumSize == null
        ? null
        : WidgetStatePropertyAll(minimumSize),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}
