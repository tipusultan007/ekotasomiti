import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/offline/sync_service.dart';
import 'pending_sync_sheet.dart';
import '../../app.dart';
import '../../l10n/l10n.dart';
import '../../core/theme/app_palette.dart';

class GlobalOfflineWrapper extends ConsumerWidget {
  final Widget child;
  const GlobalOfflineWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncServiceProvider);
    final isOffline = !syncState.isOnline;
    final isSyncing = syncState.isSyncing;
    final pendingCount = syncState.pendingCount;

    final showBanner = isOffline || isSyncing || pendingCount > 0;

    if (!showBanner) {
      return child;
    }

    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          Material(
            color: isOffline
                ? context.palette.red600 // Deep red alert
                : isSyncing
                    ? context.palette.blue600 // Blue syncing
                    : context.palette.emerald600, // Green queued
            elevation: 3,
            child: SafeArea(
              bottom: false,
              child: _buildBanner(context, ref, syncState, isOffline, isSyncing, pendingCount),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(
    BuildContext context,
    WidgetRef ref,
    SyncStatusState syncState,
    bool isOffline,
    bool isSyncing,
    int pendingCount,
  ) {
    return InkWell(
      onTap: () {
        final navCtx = rootNavigatorKey.currentContext;
        if (navCtx != null && pendingCount > 0) {
          PendingSyncSheet.show(navCtx);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(
          children: [
            if (isSyncing)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            else if (isOffline)
              const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 17)
            else
              const Icon(Icons.cloud_sync_rounded, color: Colors.white, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isOffline
                    ? (pendingCount > 0
                        ? context.l10n.offlineModeNoInternetPendingcountSaved(pendingCount)
                        : context.l10n.offlineModeNoInternetConnectionTo)
                    : isSyncing
                        ? context.l10n.syncingDataToTheServerPendingcount(pendingCount)
                        : context.l10n.syncingPendingcountOfflineItems(pendingCount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            if (isOffline)
              InkWell(
                onTap: () => ref.read(syncServiceProvider.notifier).checkConnection(),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.palette.surface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        context.l10n.retry2,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (pendingCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: context.palette.surface.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  context.l10n.pendingcount(pendingCount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
