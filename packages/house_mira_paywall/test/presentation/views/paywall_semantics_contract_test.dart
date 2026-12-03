import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/subscriptions/store_package_price.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_paywall/data/repository/paywall_repository_impl.dart';
import 'package:house_mira_paywall/domain/entities/paywall_data.dart';
import 'package:house_mira_paywall/domain/repository/paywall_repository.dart';
import 'package:house_mira_paywall/domain/usecase/get_paywall_data_usecase.dart';
import 'package:house_mira_paywall/domain/usecase/restore_purchases_usecase.dart';
import 'package:house_mira_paywall/domain/usecase/start_trial_usecase.dart';
import 'package:house_mira_paywall/presentation/cubit/paywall_cubit.dart';
import 'package:house_mira_paywall/presentation/views/paywall_screen.dart';

class _FailingPaywallRepository implements PaywallRepository {
  @override
  Future<Either<Exception, PaywallData>> getPaywallData() async {
    return Left(Exception('offline'));
  }

  @override
  Future<Either<Exception, Unit>> startTrial({required String planId}) async {
    return Left(Exception('offline'));
  }

  @override
  Future<Either<Exception, Unit>> restorePurchases() async {
    return Left(Exception('offline'));
  }
}

/// Serves the mocked catalog: no offerings, but reports the Test Store.
class _TestStoreSubscriptions extends SubscriptionService {
  @override
  Future<OfferingPrices?> getOfferingPrices() async => null;

  @override
  bool get isUsingTestStore => true;
}

PaywallCubit _buildCubit(PaywallRepository repository) => PaywallCubit(
  getPaywallDataUsecase: GetPaywallDataUsecase(repository: repository),
  startTrialUsecase: StartTrialUsecase(repository: repository),
  restorePurchasesUsecase: RestorePurchasesUsecase(repository: repository),
  subscriptionService: SubscriptionService(),
);

Future<void> _pumpScreen(WidgetTester tester, PaywallCubit cubit) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<PaywallCubit>.value(
        value: cubit,
        child: const Scaffold(body: PaywallScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  Future<void> withSemantics(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await body();
    } finally {
      handle.dispose();
    }
  }

  testWidgets('loaded paywall exposes close, plans, trial and restore', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      final cubit = _buildCubit(
        PaywallRepositoryImpl(
          subscriptionService: _TestStoreSubscriptions(),
        ),
      );
      addTearDown(cubit.close);

      await _pumpScreen(tester, cubit);

      for (final identifier in [
        PaywallSemanticsIds.close,
        PaywallSemanticsIds.plan('annual'),
        PaywallSemanticsIds.plan('monthly'),
        PaywallSemanticsIds.trialCta,
        PaywallSemanticsIds.restore,
      ]) {
        expect(
          find.bySemanticsIdentifier(identifier),
          findsOneWidget,
          reason: identifier,
        );
      }
    });
  });

  testWidgets('failed paywall exposes retry', (tester) async {
    await withSemantics(tester, () async {
      final cubit = _buildCubit(_FailingPaywallRepository());
      addTearDown(cubit.close);

      await _pumpScreen(tester, cubit);

      expect(
        find.bySemanticsIdentifier(PaywallSemanticsIds.retry),
        findsOneWidget,
      );
    });
  });
}
