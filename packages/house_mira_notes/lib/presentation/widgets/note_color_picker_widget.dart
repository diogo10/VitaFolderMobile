import 'package:flutter/material.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_notes/domain/entities/note_color.dart';
import 'package:house_mira_notes/presentation/utils/note_color_palette.dart';

/// Color swatch picker per `designs/html/01-FamilyAdmin - Notes (Create).html`:
/// exactly the 5 allowlisted swatches as large rounded tiles; the selected
/// tile gets a sand-500 border + soft ring.
class NoteColorPickerWidget extends StatelessWidget {
  const NoteColorPickerWidget({
    required this.selected,
    required this.onSelected,
    super.key,
  });
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final name in noteColorAllowlist)
          _Swatch(
            name: name,
            selected: name == selected,
            onTap: () => onSelected(name),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderWidth = selected ? 2.0 : 1.0;
    return SandSemantics(
      identifier: NotesSemanticsIds.color(name),
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: noteColorPalette[name] ?? SandPalette.sand200,
            borderRadius: BorderRadius.circular(AppConstants.radiusXL),
            border: Border.all(
              color: selected
                  ? SandPalette.sand500
                  : noteColorTilePalette[name] ?? SandPalette.sand200,
              width: borderWidth,
            ),
            boxShadow: selected
                ? [
                    const BoxShadow(
                      color: SandPalette.shadowMedium,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}
