import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

class SandBrandMark extends StatelessWidget {
  const SandBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: SandPalette.sand500,
            borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            boxShadow: const [
              BoxShadow(
                color: SandPalette.shadowMedium,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.home_rounded,
            size: 18,
            color: SandPalette.sand50,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          AppLocalizations.of(context)!.appBrandName,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: SandPalette.sand600,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
