import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class OnboardingHeaderWidget extends StatelessWidget {
  const OnboardingHeaderWidget({required this.onSkip, super.key});
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: SandPalette.sand500,
              borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            ),
            child: const Icon(
              Icons.home_rounded,
              size: 20,
              color: SandPalette.sand50,
            ),
          ),
          const Spacer(),
          // One merged node so the e2e suite finds an element that is both
          // `getByTestId('onboarding-skip')` and a button.
          SandSemantics(
            identifier: 'onboarding-skip',
            button: true,
            child: TextButton(
              onPressed: onSkip,
              child: Text(
                AppLocalizations.of(context)!.onboardingSkip,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: SandPalette.sand400,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
