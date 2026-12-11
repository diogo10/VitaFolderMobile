@Tags(['screenshot'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_theme.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_brand_mark.dart';
import 'package:house_mira_home/presentation/views/widgets/home_reminder_tile_widget.dart';
import 'package:house_mira_notes/domain/entities/note_entity.dart';
import 'package:house_mira_notes/presentation/widgets/note_card_widget.dart';
import 'package:house_mira_onboarding/presentation/views/onboarding_page_widget.dart';
import 'package:house_mira_paywall/domain/entities/paywall_plan_entity.dart';
import 'package:house_mira_paywall/presentation/widgets/paywall_plan_tile_widget.dart';
import 'package:house_mira_people/presentation/widgets/family_member_card_widget.dart';
import 'package:house_mira_people/presentation/widgets/invite_code_card_widget.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';

/// Screenshot (golden) baselines for the feature widgets users actually see.
///
/// Each test renders one widget with fixed data and the production light
/// theme, then compares the pixels against `test/goldens/widgets/`. The sand
/// kit and theme suites (`test/core/widgets/sand`, `test/theme`) cover the
/// design-system primitives; this suite pins how those primitives compose
/// into onboarding, notes, people, reminders, home and paywall surfaces.
///
/// Regenerate only on the Linux reference platform with the Flutter version
/// from `.fvmrc`:
///
/// ```bash
/// bash tool/run_screenshot_tests.sh --update
/// ```
///
/// CI runs the same script without `--update`, so pixel drift fails the
/// dedicated screenshot job while the diff artifacts stay uploadable.
void main() {
  // Inputs are fixed on purpose: a `DateTime.now()` or a locale-dependent
  // value would make the baseline drift without a code change.
  final note = NoteEntity(
    id: 'note-1',
    familyId: 'family-1',
    createdBy: 'Mira',
    title: 'Weekend plans',
    content: '**Saturday**\n- Farmer market at 10\n- Picnic in the park',
    color: 'yellow',
    createdAt: DateTime.utc(2024),
    updatedAt: DateTime.utc(2024),
  );

  const reminder = ReminderEntity(
    title: 'Home insurance renewal',
    body: 'Check the new premium before signing.',
    id: 'reminder-1',
    type: ReminderType.renewal,
    dueDate: '12/12/2026 09:30',
    repeatRule: 'never',
    status: 'pending',
    createdBy: 'Mira',
    createdAt: '01/12/2026 08:00',
  );

  const annualPlan = PaywallPlanEntity(
    id: 'annual',
    monthlyPriceLabel: r'$4.16',
    annualTotalLabel: r'$49.99',
    savePercent: 40,
  );

  Future<void> pumpScreenshot(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(400, 800),
    double padding = 24,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: SandPalette.sand50,
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(padding),
              // A min-sized Column gives every child its intrinsic height.
              // Some widgets contain a Row with an Expanded Column, which
              // would otherwise expand to the full viewport height and make
              // the baseline look like a screen instead of the widget.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [child],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('OnboardingPageWidget', () {
    testWidgets('slide render matches baseline', (tester) async {
      await pumpScreenshot(
        tester,
        const OnboardingPageWidget(
          title: 'Everything your family needs, in one place',
          subtitle:
              'Reminders, notes and shared plans — organised without the '
              'group-chat chaos.',
          hero: SandBrandMark(),
          identifier: 'onboarding-slide-1',
        ),
        size: const Size(400, 640),
        padding: 0,
      );

      await expectLater(
        find.byType(OnboardingPageWidget),
        matchesGoldenFile('../goldens/widgets/onboarding_page.png'),
      );
    });
  });

  group('NoteCardWidget', () {
    testWidgets('yellow note matches baseline', (tester) async {
      await pumpScreenshot(
        tester,
        NoteCardWidget(note: note, onTap: () {}),
      );

      await expectLater(
        find.byType(NoteCardWidget),
        matchesGoldenFile('../goldens/widgets/note_card.png'),
      );
      expect(find.text('Weekend plans'), findsOneWidget);
    });
  });

  group('FamilyMemberCardWidget', () {
    testWidgets('admin member matches baseline', (tester) async {
      await pumpScreenshot(
        tester,
        const FamilyMemberCardWidget(
          name: 'Mira Silva',
          relationship: 'Parent',
          detail: 'Online now',
          role: FamilyMemberRole.admin,
          avatarColor: SandPalette.sand500,
        ),
      );

      await expectLater(
        find.byType(FamilyMemberCardWidget),
        matchesGoldenFile('../goldens/widgets/family_member_card.png'),
      );
      expect(find.text('Mira Silva'), findsOneWidget);
    });
  });

  group('InviteCodeCardWidget', () {
    testWidgets('invite card matches baseline', (tester) async {
      await pumpScreenshot(
        tester,
        InviteCodeCardWidget(
          code: 'HM2026',
          expiresInDays: 7,
          onCopyPressed: () {},
          onSharePressed: () {},
          onClose: () {},
        ),
      );

      await expectLater(
        find.byType(InviteCodeCardWidget),
        matchesGoldenFile('../goldens/widgets/invite_code_card.png'),
      );
      expect(find.text('HM2026'), findsOneWidget);
    });
  });

  group('HomeReminderTileWidget', () {
    testWidgets('renewal tile matches baseline', (tester) async {
      await pumpScreenshot(
        tester,
        const HomeReminderTileWidget(reminder: reminder),
      );

      await expectLater(
        find.byType(HomeReminderTileWidget),
        matchesGoldenFile('../goldens/widgets/home_reminder_tile.png'),
      );
      expect(find.text('Home insurance renewal'), findsOneWidget);
    });
  });

  group('PaywallPlanTileWidget', () {
    testWidgets('selected annual plan matches baseline', (tester) async {
      await pumpScreenshot(
        tester,
        PaywallPlanTileWidget(
          plan: annualPlan,
          selected: true,
          onSelected: () {},
        ),
      );

      await expectLater(
        find.byType(PaywallPlanTileWidget),
        matchesGoldenFile('../goldens/widgets/paywall_plan_tile.png'),
      );
      expect(find.byType(PaywallPlanTileWidget), findsOneWidget);
    });
  });
}
