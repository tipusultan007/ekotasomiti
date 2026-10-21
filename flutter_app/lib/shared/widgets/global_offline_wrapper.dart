import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/offline/sync_service.dart';
import 'pending_sync_sheet.dart';
import '../../app.dart';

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
                ? const Color(0xFFDC2626) // Deep red alert
                : isSyncing
                    ? const Color(0xFF2563EB) // Blue syncing
                    : const Color(0xFF059669), // Green queued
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
                        ? 'অফলাইন মোড • ইন্টারনেট সংযোগ নেই ($pendingCount টি ডাটা জমা • অটো সিঙ্ক হবে)'
                        : 'অফলাইন মোড • সার্ভারের সাথে ইন্টারনেট সংযোগ নেই')
                    : isSyncing
                        ? 'সার্ভারে ডাটা অটো সিঙ্ক হচ্ছে... ($pendingCount টি বাকি)'
                        : '$pendingCount টি অফলাইন ডাটা দ্রুত অটো সিঙ্ক হচ্ছে...',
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
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'রিট্রাই',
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
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$pendingCount টি',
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
