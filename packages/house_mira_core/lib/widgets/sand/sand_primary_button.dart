import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class SandPrimaryButton extends StatelessWidget {
  const SandPrimaryButton({
    required this.label,
    required this.icon,
    super.key,
    this.isLoading = false,
    this.onPressed,
    this.identifier,
  });
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  /// Stable semantics identifier for the device e2e suite.
  ///
  /// Merged with the button's own semantics so the id, the `button` role and
  /// the localized label land on one node that a device runner can tap.
  final String? identifier;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;
    final showDimmed = isLoading || isDisabled;

    final material = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: isLoading
                ? SandPalette.sand500.withValues(alpha: 0.7)
                : isDisabled
                ? SandPalette.sand300
                : SandPalette.sand500,
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            boxShadow: showDimmed
                ? null
                : [
                    const BoxShadow(
                      color: SandPalette.shadowStrong,
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      SandPalette.surface,
                    ),
                  ),
                )
              else ...[
                Icon(icon, color: SandPalette.surface, size: 22),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: AppConstants.fontSizeBodyLarge,
                      color: SandPalette.surface,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final identifier = this.identifier;
    if (identifier == null) return material;
    return SandSemantics(identifier: identifier, button: true, child: material);
  }
}
