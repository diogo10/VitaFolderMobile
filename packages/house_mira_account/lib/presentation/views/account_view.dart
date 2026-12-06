import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_account/presentation/cubit/account_state.dart';
import 'package:house_mira_account/presentation/views/account_loaded_widget.dart';
import 'package:house_mira_account/presentation/views/no_account_view.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

class AccountView extends StatefulWidget {
  const AccountView({
    super.key,
    this.onAuthChanged,
    this.showAppleLogin = false,
  });

  /// Refreshes the visited tabs after sign-in/out or account deletion.
  /// Wired by the route builder to the coordinator's refreshAll; `null`
  /// until a tab has been visited, in which case there is nothing to refresh
  /// (tabs load on first visit).
  final void Function()? onAuthChanged;

  /// Whether the "Continue with Apple" button may be rendered.
  ///
  /// Forwarded from the Remote Config flag `show_apple_login` (defaults to
  /// `false`, so the button stays hidden until the flag is enabled).
  final bool showAppleLogin;

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<AccountCubit>().loadAccount());
  }

  // Sibling tab cubits live in their own StatefulShellBranch subtrees, so
  // they are not in this view's provider scope. The route builder injects
  // [onAuthChanged], which refreshes only visited tabs (unvisited tabs stay
  // unbuilt and load on first visit).
  void _refreshAllTabs() {
    widget.onAuthChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccountCubit, AccountState>(
      listener: (context, state) {
        final l = AppLocalizations.of(context)!;

        if (state is AccountLogoutSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            SnackBar(
              // Stable e2e anchor: the copy is localized, the id is not. The
              // login suite waits for this snackbar to clear before scrolling
              // the signed-out form into view, because a fixed snackbar sits
              // where the synthesized viewport scroll starts and swallows it.
              content: Semantics(
                identifier: 'account-signed-out',
                container: true,
                liveRegion: true,
                child: Text(l.accountSignedOut),
              ),
            ),
          );

          _refreshAllTabs();
        }

        if (state is AccountDeletedSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l.accountDeletedSuccess)));

          _refreshAllTabs();
        }

        if (state is AccountDeleteFailed) {
          final message = switch (state.code) {
            AccountDeleteErrorCode.soleOwner => l.accountDeleteSoleOwner,
            AccountDeleteErrorCode.sendFailed => l.accountDeleteFailed,
          };
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }

        if (state is AccountLoginSuccess) {
          _refreshAllTabs();
        }

        if (state is LoginFailed) {
          final message = switch (state.code) {
            AccountLoginErrorCode.googleSignInFailed =>
              l.accountGoogleSignInFailed,
            AccountLoginErrorCode.appleSignInFailed =>
              l.accountAppleSignInFailed,
            AccountLoginErrorCode.invalidCredentials ||
            AccountLoginErrorCode.unexpected => l.accountLoginFailed,
          };
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              // Stable e2e anchor: the copy is localized, the id is not.
              content: Semantics(
                identifier: 'account-login-error',
                container: true,
                liveRegion: true,
                child: Text(message),
              ),
            ),
          );
        }

        if (state is PasswordResetSent) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l.accountPasswordResetSent)));
        }

        if (state is PasswordResetError) {
          final message = switch (state.code) {
            PasswordResetErrorCode.emptyEmail =>
              l.accountPasswordResetEnterEmail,
            PasswordResetErrorCode.sendFailed => l.accountPasswordResetFailed,
          };
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) {
        if (state is AccountLoading ||
            state is AccountDeleting ||
            state is AccountDeleteFailed) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is NoAccount ||
            state is AccountLogoutSuccess ||
            state is AccountDeletedSuccess ||
            state is LoginFailed ||
            state is PasswordResetSent ||
            state is PasswordResetError) {
          return NoAccountView(showAppleLogin: widget.showAppleLogin);
        }

        if (state is AccountLoaded) {
          return const AccountLoadedWidget();
        }

        return const SizedBox.shrink();
      },
    );
  }
}
