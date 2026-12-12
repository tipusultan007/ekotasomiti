import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/offline/sync_service.dart';
import 'pending_sync_sheet.dart';
import '../../l10n/l10n.dart';
import '../../core/theme/app_palette.dart';

class ConnectivityBanner extends ConsumerWidget {
  final bool compact;
  const ConnectivityBanner({super.key, this.compact = false});

  Future<void> _handleSync(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(syncServiceProvider.notifier).syncPendingTransactions();

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              result.synced > 0 ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(result.message)),
          ],
        ),
        backgroundColor: result.synced > 0 ? context.palette.green600 : context.palette.amber600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncServiceProvider);

    if (syncState.isOnline && syncState.pendingCount == 0 && !syncState.isSyncing) {
      return const SizedBox.shrink();
    }

    if (compact) {
      return _buildCompactBadge(context, ref, syncState);
    }

    return _buildFullBanner(context, ref, syncState);
  }

  Widget _buildCompactBadge(BuildContext context, WidgetRef ref, SyncStatusState syncState) {
    if (syncState.isSyncing) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.palette.blue50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.palette.blue500.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: context.palette.blue600),
            ),
            SizedBox(width: 6),
            Text(
              context.l10n.syncing,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.blue600),
            ),
          ],
        ),
      );
    }

    if (!syncState.isOnline) {
      return InkWell(
        onTap: () {
          if (syncState.pendingCount > 0) {
            PendingSyncSheet.show(context);
          } else {
            ref.read(syncServiceProvider.notifier).checkConnection().then((online) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(online
                        ? context.l10n.internetConnectionIsOn
                        : context.l10n.offlineModeCouldNotReachThe),
                    backgroundColor: online ? context.palette.green600 : context.palette.amber700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            });
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: context.palette.amber50,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.palette.amber500.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 13, color: context.palette.amber600),
              const SizedBox(width: 4),
              Text(
                syncState.pendingCount > 0 ? context.l10n.offlinePendingcount(syncState.pendingCount) : context.l10n.offline,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.amber700),
              ),
            ],
          ),
        ),
      );
    }

    // Online but has pending items
    return InkWell(
      onTap: () => _handleSync(context, ref),
      onLongPress: () => PendingSyncSheet.show(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.palette.emerald50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.palette.emerald500.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sync_rounded, size: 14, color: context.palette.emerald600),
            const SizedBox(width: 4),
            Text(
              context.l10n.syncPendingcount(syncState.pendingCount),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.emerald700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullBanner(BuildContext context, WidgetRef ref, SyncStatusState syncState) {
    if (!syncState.isOnline) {
      return InkWell(
        onTap: () {
          if (syncState.pendingCount > 0) {
            PendingSyncSheet.show(context);
          } else {
            ref.read(syncServiceProvider.notifier).checkConnection();
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: context.palette.amber100,
            border: Border(bottom: BorderSide(color: context.palette.amber200)),
          ),
          child: Row(
            children: [
              Icon(Icons.cloud_off_rounded, size: 16, color: context.palette.amber700),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  syncState.pendingCount > 0
                      ? context.l10n.workingOfflinePendingcountCollectionsWaitingTo(syncState.pendingCount)
                      : context.l10n.workingOfflineDataWillBeSaved,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.amber800),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(syncServiceProvider.notifier).checkConnection(),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(context.l10n.check, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.palette.amber700)),
              ),
            ],
          ),
        ),
      );
    }

    if (syncState.isSyncing) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: context.palette.blue50,
          border: Border(bottom: BorderSide(color: context.palette.blue200)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: context.palette.blue600),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.syncingOfflineCollectionsToTheServer,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.blue700),
              ),
            ),
          ],
        ),
      );
    }

    if (syncState.pendingCount > 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: context.palette.green50,
          border: Border(bottom: BorderSide(color: context.palette.green200)),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_upload_outlined, size: 16, color: context.palette.green700),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: () => PendingSyncSheet.show(context),
                child: Text(
                  context.l10n.pendingcountOfflineTransactionsReadyToSync(syncState.pendingCount),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.palette.green800),
                ),
              ),
            ),
            TextButton(
              onPressed: () => _handleSync(context, ref),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: context.palette.green800,
              ),
              child: Text(context.l10n.syncNow, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
