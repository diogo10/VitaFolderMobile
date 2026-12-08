import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_paywall/domain/entities/paywall_plan_entity.dart';

/// A selectable subscription plan pill from the paywall design. Titles and
/// notes resolve from [plan.id] via `AppLocalizations`; prices arrive on
/// the mocked entity.
class PaywallPlanTileWidget extends StatelessWidget {
  const PaywallPlanTileWidget({
    required this.plan,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PaywallPlanEntity plan;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return SandSemantics(
      identifier: PaywallSemanticsIds.plan(plan.id),
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelected,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          child: Container(
            decoration: BoxDecoration(
              color: SandPalette.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              border: Border.all(
                color: selected ? SandPalette.sand500 : SandPalette.sand100,
                width: selected ? 2 : 1,
              ),
              boxShadow: [
                if (selected)
                  const BoxShadow(
                    color: SandPalette.shadowMedium,
                    blurRadius: 18,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? SandPalette.sand500
                            : SandPalette.sand200,
                        width: 2,
                      ),
                    ),
                    child: selected
                        ? Center(
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: SandPalette.sand500,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // A Wrap keeps the savings badge beside the title when
                        // it fits and drops it onto a second line on narrow
                        // phones, where the Portuguese badge would overflow.
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _titleFor(plan.id, l),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: AppConstants.fontFamilyDisplay,
                                fontWeight: FontWeight.w700,
                                color: SandPalette.sand700,
                                fontSize: AppConstants.fontSizeBodyMedium,
                              ),
                            ),
                            if (plan.savePercent != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: StatusColors.successSoft,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusSM,
                                  ),
                                ),
                                child: Text(
                                  l.paywallSaveBadge(plan.savePercent!),
                                  style: const TextStyle(
                                    fontFamily: AppConstants.fontFamily,
                                    fontWeight: FontWeight.w700,
                                    color: StatusColors.successInk,
                                    fontSize: AppConstants.fontSizeNavLabel,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _noteFor(plan, l),
                          style: const TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            color: SandPalette.sand300,
                            fontSize: AppConstants.fontSizeBodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        plan.monthlyPriceLabel,
                        style: const TextStyle(
                          fontFamily: AppConstants.fontFamilyDisplay,
                          fontWeight: FontWeight.w700,
                          color: SandPalette.sand700,
                          fontSize: AppConstants.fontSizeSectionTitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.paywallPerMonth,
                        style: const TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          color: SandPalette.sand300,
                          fontSize: AppConstants.fontSizeBodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _titleFor(String id, AppLocalizations l) {
    return switch (id) {
      'monthly' => l.paywallMonthlyTitle,
      _ => l.paywallAnnualTitle,
    };
  }

  String _noteFor(PaywallPlanEntity plan, AppLocalizations l) {
    if (plan.isAnnual && plan.annualTotalLabel != null) {
      return l.paywallAnnualNote(plan.annualTotalLabel!);
    }
    return l.paywallMonthlyNote;
  }
}
