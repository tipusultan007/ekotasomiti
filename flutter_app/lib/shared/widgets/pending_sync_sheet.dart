import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/offline/sync_service.dart';
import '../helpers/currency_formatter.dart';
import '../helpers/date_formatter.dart';
import '../../l10n/l10n.dart';
import '../../core/theme/app_palette.dart';

class PendingSyncSheet extends ConsumerStatefulWidget {
  const PendingSyncSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const PendingSyncSheet(),
    );
  }

  @override
  ConsumerState<PendingSyncSheet> createState() => _PendingSyncSheetState();
}

class _PendingSyncSheetState extends ConsumerState<PendingSyncSheet> {
  bool _isSyncing = false;

  Future<void> _performSync() async {
    setState(() => _isSyncing = true);
    final syncService = ref.read(syncServiceProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final result = await syncService.syncPendingTransactions();
      if (mounted) {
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
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(context.l10n.syncFailedE(e)),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(syncServiceProvider);
    final syncService = ref.read(syncServiceProvider.notifier);
    final pendingItems = syncService.getPendingItems();

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: context.palette.grey300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.offlineCollections,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.palette.slate900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.lengthTransactionsWaitingToSyncTo(pendingItems.length),
                      style: TextStyle(fontSize: 12, color: context.palette.slate500),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // List
          if (pendingItems.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Column(
                children: [
                  Icon(Icons.cloud_done_rounded, size: 56, color: Colors.green.shade400),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.noOfflineTransactionsWaiting,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: context.palette.slate800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.allTransactionsAreSavedOnThe,
                    style: TextStyle(fontSize: 12, color: context.palette.slate500),
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shrinkWrap: true,
                itemCount: pendingItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = pendingItems[index];
                  final data = item['data'] as Map? ?? {};
                  final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
                  final title = item['title']?.toString() ?? context.l10n.collection;
                  final dateStr = (data['txn_date'] ?? data['collection_date'])?.toString() ?? '';
                  final key = item['_key'];

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.palette.slate50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.palette.slate200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: context.palette.amber100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.cloud_off_rounded, color: context.palette.amber600, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.slate900),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                dateStr.isNotEmpty ? DateFormatter.display(dateStr) : context.l10n.todaySCollection,
                                style: TextStyle(fontSize: 11, color: context.palette.slate500),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.simple(amount),
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.palette.slate900),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey),
                          tooltip: context.l10n.delete,
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(context.l10n.confirm),
                                content: Text(context.l10n.doYouWantToDeleteThis),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.no3)),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: Text(context.l10n.delete),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await syncService.removePendingItem(key);
                              setState(() {});
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          // Bottom Action
          Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.of(context).padding.bottom + 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final online = await syncService.checkConnection();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(online ? context.l10n.internetConnectionIsOn : context.l10n.couldNotReachTheServer),
                            backgroundColor: online ? context.palette.green600 : context.palette.amber600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.network_check_rounded, size: 18),
                    label: Text(context.l10n.checkConnection),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                if (pendingItems.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: (_isSyncing || syncState.isSyncing) ? null : _performSync,
                      icon: (_isSyncing || syncState.isSyncing)
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.sync_rounded, size: 18),
                      label: Text(
                        (_isSyncing || syncState.isSyncing) ? context.l10n.syncing : context.l10n.syncNowLength(pendingItems.length),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.palette.blue600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
