import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

/// Empty-list state per `designs/html/01-FamilyAdmin - Notes (Empty).html`:
/// white illustration tile with a document + amber add badge, copy,
/// and a "Create Your First Note" CTA.
class NotesEmptyWidget extends StatelessWidget {
  const NotesEmptyWidget({super.key, this.onCreate});

  /// Optional create callback (wired by the view; null renders text only).
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 64),
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              color: SandPalette.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusArt),
              boxShadow: const [
                BoxShadow(
                  color: SandPalette.shadowMedium,
                  blurRadius: 48,
                  offset: Offset(0, 18),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 76,
                  height: 88,
                  decoration: BoxDecoration(
                    color: SandPalette.sand200,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: SandPalette.surface,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(AppConstants.radiusSM),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: ClipPath(
                          clipper: _FoldClipper(),
                          child: Container(
                            width: 28,
                            height: 28,
                            color: SandPalette.sand300,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 52,
                  right: 40,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AccentColors.amberSoft,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSheet,
                      ),
                      border: Border.all(color: AccentColors.amberTile),
                      boxShadow: [
                        BoxShadow(
                          color: AccentColors.amberIcon.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.add_rounded,
                        size: 22,
                        color: AccentColors.amberIcon,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Text(
            l.notesEmptyTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppConstants.fontFamilyDisplay,
              fontSize: AppConstants.fontSizeScreenTitle,
              fontWeight: FontWeight.w700,
              color: SandPalette.sand700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              l.notesEmptyMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppConstants.fontSizeBodyMedium,
                color: SandPalette.sand400,
                height: 1.5,
              ),
            ),
          ),
          if (onCreate != null) ...[
            const SizedBox(height: 32),
            SizedBox(
              height: 60,
              // The Portuguese CTA is wider than the English one and can
              // exceed a 320dp phone once the button padding is applied.
              // Scale the pill down instead of overflowing the row.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SandSemantics(
                  identifier: NotesSemanticsIds.emptyCreate,
                  button: true,
                  child: FilledButton(
                    onPressed: onCreate,
                    style: sandPrimaryButtonStyle(
                      radius: AppConstants.radiusLG,
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.notesEmptyCreateButton,
                          style: const TextStyle(
                            fontFamily: AppConstants.fontFamilyDisplay,
                            fontSize: AppConstants.fontSizeBodyLarge,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Right-triangle fold for the document illustration corner.
class _FoldClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_FoldClipper oldClipper) => false;
}
