import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_account/presentation/cubit/account_state.dart';
import 'package:house_mira_account/presentation/views/account_header_widget.dart';
import 'package:house_mira_account/presentation/views/account_settings_widget.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

class AccountLoadedWidget extends StatelessWidget {
  const AccountLoadedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<AccountCubit, AccountState>(
      (cubit) => cubit.state,
    );

    if (state is! AccountLoaded) {
      return const SizedBox.shrink();
    }

    final loadedState = state;

    return Semantics(
      // Post-login anchor for the e2e suite: the signed-in account tree is
      // the only place this identifier exists.
      identifier: 'account-loaded',
      container: true,
      child: Scaffold(
        // The account tab paints its own sand page background so the
        // surface reaches every edge (status bar, overscroll and the space
        // below short content), independent of the shell's scaffold.
        backgroundColor: SandPalette.sand50,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountHeaderWidget(
                  userName: loadedState.userName,
                  email: loadedState.email,
                ),
                AccountSettingsWidget(familyCode: loadedState.familyCode),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
