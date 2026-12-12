import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../helpers/error_handler.dart';

class AppErrorWidget extends StatelessWidget {
  final dynamic error;
  final String? message;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  const AppErrorWidget({
    super.key,
    this.error,
    this.message,
    this.onRetry,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semanticColors;
    final colors = context.colors;
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    final displayMessage = message != null && message!.isNotEmpty
        ? AppErrorHandler.getMessage(message, isBn: isBn)
        : AppErrorHandler.getMessage(error, isBn: isBn);

    final isNetwork = displayMessage.contains('ইন্টারনেট') ||
        displayMessage.contains('নেটওয়ার্ক') ||
        displayMessage.contains('সংযোগ') ||
        displayMessage.contains('Timeout') ||
        RegExp('internet|network|connection|timed out', caseSensitive: false).hasMatch(displayMessage);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isNetwork ? sem.warningContainer : sem.dangerContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNetwork ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                size: 48,
                color: isNetwork ? sem.warning : sem.danger,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isNetwork ? l10n.connectionIssue : l10n.failedToLoadData,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              displayMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: sem.textMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (onRetry != null || onRefresh != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  if (onRetry != null) {
                    onRetry!();
                  } else if (onRefresh != null) {
                    onRefresh!();
                  }
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.retry, style: const TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
