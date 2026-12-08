import 'package:flutter/material.dart';
import 'package:house_mira_core/auth/auth_state_notifier.dart'
    show AuthStateNotifier;

/// Transient loading screen shown while the authentication state is being
/// determined (session recovery on app restart).
///
/// The router redirects here until [AuthStateNotifier.isInitialized] becomes
/// true, which prevents a flash of unauthenticated content (FOUNC).
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
