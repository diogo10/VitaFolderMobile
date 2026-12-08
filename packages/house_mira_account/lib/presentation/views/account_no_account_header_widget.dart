import 'package:flutter/material.dart';
import 'package:house_mira_core/config/build_flags.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_brand_mark.dart';

class AccountNoAccountHeaderWidget extends StatelessWidget {
  const AccountNoAccountHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: SandBrandMark()),
        const SizedBox(height: 24),
        const Center(child: _AccountNoAccountHeroWidget()),
        const SizedBox(height: 24),
        Text.rich(
          TextSpan(
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: AppConstants.fontSizeHeadlineMedium,
              height: 1.18,
              fontWeight: FontWeight.w700,
            ),
            children: [
              TextSpan(
                text: l.accountNoAccountTitleTop,
                style: const TextStyle(color: SandPalette.sand700),
              ),
              const TextSpan(text: '\n'),
              TextSpan(
                text: l.accountNoAccountTitleBottom,
                style: const TextStyle(color: SandPalette.sand500),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 270),
          child: Text(
            l.accountNoAccountSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SandPalette.sand400,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _AccountNoAccountChip(
              label: l.accountNoAccountChipChores,
              icon: Icons.cleaning_services_rounded,
              background: AccentColors.amberSoft,
              foreground: AccentColors.amberInk,
              border: AccentColors.amberBorder,
              iconColor: AccentColors.amberIcon,
            ),
            _AccountNoAccountChip(
              label: l.accountNoAccountChipAppointments,
              icon: Icons.event_available_rounded,
              background: AccentColors.blueSoft,
              foreground: AccentColors.blueInk,
              border: AccentColors.blueBorder,
              iconColor: AccentColors.blueIcon,
            ),
            _AccountNoAccountChip(
              label: l.accountNoAccountChipFamilyCircle,
              icon: Icons.groups_rounded,
              background: AccentColors.roseSoft,
              foreground: AccentColors.roseInk,
              border: AccentColors.roseBorder,
              iconColor: AccentColors.roseIcon,
            ),
          ],
        ),
      ],
    );
  }
}

class _AccountNoAccountHeroWidget extends StatelessWidget {
  const _AccountNoAccountHeroWidget();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 160,
            height: 160,
            decoration: const BoxDecoration(
              color: SandPalette.sand100,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: SandPalette.sand200.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
          ),
          _FloatAnimation(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: SandPalette.sand500,
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                boxShadow: const [
                  BoxShadow(
                    color: SandPalette.shadowStrong,
                    blurRadius: 32,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.family_restroom_rounded,
                size: 32,
                color: SandPalette.sand50,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 12,
            child: SizedBox(
              width: 80,
              height: 32,
              child: Stack(
                children: [
                  const _HeroAvatar(
                    image: 'assets/images/onboarding/avatar_1.jpg',
                    left: 0,
                  ),
                  const _HeroAvatar(
                    image: 'assets/images/onboarding/avatar_2.jpg',
                    left: 24,
                  ),
                  Positioned(
                    left: 48,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: SandPalette.sand400,
                        shape: BoxShape.circle,
                        border: Border.all(color: SandPalette.sand50, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '+3',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: SandPalette.sand50,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: SandPalette.surface,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                border: Border.all(color: SandPalette.sand100),
                boxShadow: const [
                  BoxShadow(
                    color: SandPalette.shadowSoft,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.notifications_rounded,
                size: 18,
                color: SandPalette.sand500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar({required this.image, required this.left});
  final String image;
  final double left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: SandPalette.sand50, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(image, fit: BoxFit.cover),
      ),
    );
  }
}

class _AccountNoAccountChip extends StatelessWidget {
  const _AccountNoAccountChip({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.border,
    required this.iconColor,
  });
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color border;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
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
        offset: Offset(0, -8 * Curves.easeInOut.transform(controller.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}
