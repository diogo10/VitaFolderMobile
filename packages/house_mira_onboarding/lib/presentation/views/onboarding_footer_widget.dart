import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class OnboardingFooterWidget extends StatelessWidget {
  const OnboardingFooterWidget({
    required this.isLastPage,
    required this.onNext,
    super.key,
  });
  final bool isLastPage;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final button = DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [SandPalette.sand500, SandPalette.sand600],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        boxShadow: const [
          BoxShadow(
            color: SandPalette.shadowStrong,
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onNext,
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLastPage ? l.onboardingGetStarted : l.onboardingNextStep,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: SandPalette.surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isLastPage
                      ? Icons.auto_awesome_rounded
                      : Icons.chevron_right_rounded,
                  size: 18,
                  color: SandPalette.surface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Two ids on purpose: advancing and finishing are different behaviors, so
    // the e2e suite asserts the state without matching localized copy.
    return SandSemantics(
      identifier: isLastPage ? 'onboarding-cta-finish' : 'onboarding-cta-next',
      button: true,
      child: button,
    );
  }
}
