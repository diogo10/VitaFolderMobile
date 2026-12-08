import 'package:flutter/material.dart';
import 'package:house_mira_core/config/build_flags.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

class OnboardingFamilyHeroWidget extends StatelessWidget {
  const OnboardingFamilyHeroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SizedBox(
      width: 260,
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _PulseAnimation(
            child: Container(
              width: 256,
              height: 256,
              decoration: const BoxDecoration(
                color: SandPalette.sand200,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: _FloatAnimation(
                child: Container(
                  width: 192,
                  height: 192,
                  decoration: BoxDecoration(
                    color: SandPalette.surface,
                    borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                    border: Border.all(color: SandPalette.surface, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: SandPalette.shadowMedium,
                        blurRadius: 32,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/onboarding/family_photo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 42,
            right: 6,
            child: _TagBadge(
              label: l.onboardingAtHome,
              background: AccentColors.greenTile,
              foreground: StatusColors.success,
            ),
          ),
          Positioned(
            bottom: 34,
            left: 2,
            child: _TagBadge(
              label: l.onboardingAtWork,
              background: AccentColors.blueTile,
              foreground: AccentColors.blueInk,
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingRemindersHeroWidget extends StatelessWidget {
  const OnboardingRemindersHeroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 8,
            left: 0,
            child: Transform.rotate(
              angle: -0.05,
              child: Transform.translate(
                offset: const Offset(0, 12),
                child: _FloatAnimation(
                  child: _ReminderCard(
                    icon: Icons.medication_rounded,
                    iconBackground: StatusColors.errorSoft,
                    iconColor: StatusColors.error,
                    title: l.onboardingReminderMedicineTitle,
                    subtitle: l.onboardingReminderMedicineTime,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 96,
            right: 0,
            child: Transform.rotate(
              angle: 0.035,
              child: _ReminderCard(
                icon: Icons.notifications_rounded,
                iconBackground: SandPalette.sand500,
                iconColor: SandPalette.surface,
                title: l.onboardingReminderGroceryTitle,
                subtitle: l.onboardingReminderGroceryTime,
                avatars: const [
                  'assets/images/onboarding/avatar_1.jpg',
                  'assets/images/onboarding/avatar_2.jpg',
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingSecurityHeroWidget extends StatelessWidget {
  const OnboardingSecurityHeroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SizedBox(
      width: 280,
      height: 320,
      child: _FloatAnimation(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: SandPalette.sand500,
                borderRadius: BorderRadius.circular(AppConstants.radiusArt),
                boxShadow: const [
                  BoxShadow(
                    color: SandPalette.shadowMedium,
                    blurRadius: 32,
                    offset: Offset(0, 18),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shield_rounded,
                size: 64,
                color: SandPalette.sand50,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: SandPalette.surface,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                border: Border.all(color: SandPalette.sand100),
                boxShadow: const [
                  BoxShadow(
                    color: SandPalette.shadowMedium,
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 14,
                    color: SandPalette.sand500,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l.onboardingEndToEndEncryption,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: SandPalette.sand600,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  const _TagBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: foreground.withValues(alpha: 0.25)),
        boxShadow: const [
          BoxShadow(
            color: SandPalette.shadowSoft,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: AppConstants.fontSizeBodySmall,
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.avatars,
  });
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<String>? avatars;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SandPalette.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        border: Border.all(color: SandPalette.sand100),
        boxShadow: const [
          BoxShadow(
            color: SandPalette.shadowMedium,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: SandPalette.sand700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: SandPalette.sand400),
                ),
              ],
            ),
          ),
          if (avatars != null) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 44,
              height: 24,
              child: Stack(
                children: [
                  for (var i = 0; i < avatars!.length; i++)
                    Positioned(
                      left: i * 20.0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: SandPalette.surface,
                            width: 2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(avatars![i], fit: BoxFit.cover),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FloatAnimation extends StatefulWidget {
  const _FloatAnimation({required this.child});
  final Widget child;

  @override
  State<_FloatAnimation> createState() => _FloatAnimationState();
}

class _FloatAnimationState extends State<_FloatAnimation>
    with SingleTickerProviderStateMixin {
  /// Null in e2e builds ([BuildFlags.e2eMode]): a forever-repeating animation
  /// races every device snapshot and can wedge the iOS automation runner.
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!BuildFlags.e2eMode) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 4),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => Transform.translate(
        // Same ease-in-out curve and -15px travel as the tween version, read
        // straight off the controller so nothing is rebuilt per frame.
        offset: Offset(0, -15 * Curves.easeInOut.transform(controller.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _PulseAnimation extends StatefulWidget {
  const _PulseAnimation({required this.child});
  final Widget child;

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  /// Null in e2e builds; see [_FloatAnimationState._controller].
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!BuildFlags.e2eMode) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 3),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final curved = Curves.easeInOut.transform(controller.value);
        return Opacity(
          opacity: 0.5 + 0.3 * curved,
          child: Transform.scale(scale: 1 + 0.05 * curved, child: child),
        );
      },
      child: widget.child,
    );
  }
}
