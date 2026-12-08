import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class RemindersErrorWidget extends StatelessWidget {
  const RemindersErrorWidget({super.key, this.onRetry});
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: StatusColors.error,
          ),
          const SizedBox(height: 16),
          Text(
            l.remindersErrorTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: SandPalette.sand700),
          ),
          const SizedBox(height: 8),
          Text(
            l.remindersErrorDescription,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SandPalette.sand700.withValues(alpha: 0.5),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            SandSemantics(
              identifier: RemindersSemanticsIds.errorRetry,
              button: true,
              child: FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l.remindersErrorRetry),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
