import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class AddFamilyMemberCardWidget extends StatelessWidget {
  const AddFamilyMemberCardWidget({super.key, this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SandSemantics(
      identifier: PeopleSemanticsIds.addMember,
      button: true,
      child: Material(
        color: SandPalette.sand50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          side: const BorderSide(color: SandPalette.sand400, width: 1.5),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: SandPalette.sand100,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                    border: Border.all(color: SandPalette.sand200),
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: SandPalette.sand400,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.peopleWidgetsAddFamilyMemberTitle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: SandPalette.sand400,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.peopleWidgetsAddFamilyMemberSubtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SandPalette.sand300,
                          fontSize: AppConstants.fontSizeLabelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: SandPalette.sand100,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: SandPalette.sand300,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
