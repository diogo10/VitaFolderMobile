import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_paywall/presentation/cubit/paywall_cubit.dart';
import 'package:house_mira_paywall/presentation/cubit/paywall_state.dart';
import 'package:house_mira_paywall/presentation/widgets/paywall_feature_card_widget.dart';
import 'package:house_mira_paywall/presentation/widgets/paywall_plan_tile_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

/// HouseMira Pro paywall, converted from
/// `designs/html/01-FamilyAdmin - PayWall.html`.
///
/// The catalog comes from live RevenueCat offerings (mocked fallback on
/// Test Store builds); the trial/restore actions surface a placeholder snackbar.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<PaywallCubit>().loadPaywall());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: SandPalette.sand50,
      body: SafeArea(
        child: BlocConsumer<PaywallCubit, PaywallState>(
          listener: (context, state) {
            if (state is PaywallTrialStarted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l.paywallTrialStarted)));
            }
            if (state is PaywallRestoreCompleted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(l.paywallRestoreStarted)),
                );
            }
            if (state is PaywallActionFailed) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l.paywallLoadFailed)));
            }
          },
          builder: (context, state) {
            if (state is PaywallLoadFailed) {
              return Column(
                children: [
                  _TopBar(title: l.paywallTitle),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l.paywallLoadFailed,
                            style: const TextStyle(color: SandPalette.sand500),
                          ),
                          const SizedBox(height: 16),
                          SandSemantics(
                            identifier: PaywallSemanticsIds.retry,
                            button: true,
                            child: TextButton(
                              onPressed: () =>
                                  context.read<PaywallCubit>().loadPaywall(),
                              child: Text(l.paywallRetry),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            if (state is! PaywallLoaded) {
              return Column(
                children: [
                  _TopBar(title: l.paywallTitle),
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }

            final loaded = state;
            final cubit = context.read<PaywallCubit>();

            return Column(
              children: [
                _TopBar(title: l.paywallTitle),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AccentColors.amberSoft,
                            border: Border.all(color: AccentColors.amberTile),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: AccentColors.amberIcon,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l.paywallLimitReached,
                                style: const TextStyle(
                                  fontFamily: AppConstants.fontFamilyDisplay,
                                  fontWeight: FontWeight.w600,
                                  color: AccentColors.amberInk,
                                  fontSize: AppConstants.fontSizeBodySmall,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l.paywallHeadline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppConstants.fontFamilyDisplay,
                            fontWeight: FontWeight.w800,
                            color: SandPalette.sand700,
                            fontSize: AppConstants.fontSizeScreenTitle,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l.paywallSubtext,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            color: SandPalette.sand300,
                            fontSize: AppConstants.fontSizeBodyMedium,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ...loaded.data.features.asMap().entries.map((entry) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom:
                                  entry.key < loaded.data.features.length - 1
                                  ? 12
                                  : 0,
                            ),
                            child: PaywallFeatureCardWidget(
                              feature: entry.value,
                            ),
                          );
                        }),
                        const SizedBox(height: 32),
                        ...loaded.data.plans.asMap().entries.map((entry) {
                          final plan = entry.value;
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: entry.key < loaded.data.plans.length - 1
                                  ? 12
                                  : 0,
                            ),
                            child: PaywallPlanTileWidget(
                              plan: plan,
                              selected: plan.id == loaded.selectedPlanId,
                              onSelected: () => cubit.selectPlan(plan.id),
                            ),
                          );
                        }),
                        const SizedBox(height: 24),
                        SandPrimaryButton(
                          identifier: PaywallSemanticsIds.trialCta,
                          label: l.paywallCtaTrial,
                          icon: Icons.bolt_rounded,
                          isLoading: loaded.isActing,
                          onPressed: loaded.isActing
                              ? null
                              : () => unawaited(cubit.startTrial()),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.paywallTerms,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            color: SandPalette.sand300,
                            fontSize: AppConstants.fontSizeNavLabel,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SandSemantics(
                          identifier: PaywallSemanticsIds.restore,
                          button: true,
                          child: TextButton(
                            onPressed: loaded.isActing
                                ? null
                                : () => unawaited(cubit.restorePurchases()),
                            child: Text(
                              l.paywallRestore,
                              style: const TextStyle(
                                fontFamily: AppConstants.fontFamilyDisplay,
                                fontWeight: FontWeight.w600,
                                color: SandPalette.sand300,
                                fontSize: AppConstants.fontSizeBodySmall,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          SandSemantics(
            identifier: PaywallSemanticsIds.close,
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => context.pop(),
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: SandPalette.surface,
                    border: Border.all(color: SandPalette.sand100),
                    boxShadow: const [
                      BoxShadow(
                        color: SandPalette.shadowSoft,
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: SandPalette.sand400,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: SandPalette.sand600,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: SandPalette.sand50,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppConstants.fontFamilyDisplay,
                      fontWeight: FontWeight.w700,
                      color: SandPalette.sand700,
                      fontSize: AppConstants.fontSizeBodyLarge,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}
