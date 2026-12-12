import 'dart:async';
import 'dart:math';
import 'dart:ui' show Locale;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../offline/hive_boxes.dart';
import '../../features/auth/auth_provider.dart';
import '../../l10n/l10n.dart';

class SyncResult {
  final int synced;
  final int failed;
  final String message;
  final bool isOffline;

  const SyncResult({
    required this.synced,
    required this.failed,
    required this.message,
    this.isOffline = false,
  });
}

class SyncStatusState {
  final bool isOnline;
  final bool isSyncing;
  final int pendingCount;
  final DateTime? lastSyncTime;
  final String? lastMessage;

  const SyncStatusState({
    this.isOnline = true,
    this.isSyncing = false,
    this.pendingCount = 0,
    this.lastSyncTime,
    this.lastMessage,
  });

  SyncStatusState copyWith({
    bool? isOnline,
    bool? isSyncing,
    int? pendingCount,
    DateTime? lastSyncTime,
    String? lastMessage,
  }) {
    return SyncStatusState(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}

class SyncService extends StateNotifier<SyncStatusState> {
  final ApiClient _apiClient;
  final Box _pendingBox = Hive.box(HiveBoxes.pendingSync);
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _periodicSyncTimer;
  Timer? _debounceSyncTimer;
  bool _isDisposed = false;

  SyncService(this._apiClient)
      : super(SyncStatusState(
          isOnline: true, // Optimistic default
          pendingCount: Hive.box(HiveBoxes.pendingSync).length,
        )) {
    _init();
  }

  void _init() async {
    // 1. Initial connectivity check with Android cold-start recovery
    final initialOnline = await checkConnection();
    if (initialOnline && pendingCount > 0) {
      _scheduleAutoSync(delay: const Duration(milliseconds: 500));
    }

    // 2. Cold-start retry: Android network callbacks may take 600-1200ms to register
    Future.delayed(const Duration(milliseconds: 700), () async {
      if (!_isDisposed) {
        final online = await checkConnection();
        if (online && pendingCount > 0) {
          _scheduleAutoSync(delay: Duration.zero);
        }
      }
    });
    Future.delayed(const Duration(milliseconds: 2000), () async {
      if (!_isDisposed) {
        final online = await checkConnection();
        if (online && pendingCount > 0) {
          _scheduleAutoSync(delay: Duration.zero);
        }
      }
    });

    // 3. Listen for network changes
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) async {
        if (_isDisposed) return;
        final hasAdapter = results.isNotEmpty && !results.contains(ConnectivityResult.none);

        if (hasAdapter) {
          // Verify actual server reachability when network adapter connects
          final reachable = await _apiClient.checkReachability();
          state = state.copyWith(isOnline: reachable);

          if (reachable && pendingCount > 0) {
            _scheduleAutoSync(delay: const Duration(milliseconds: 300));
          }
        } else {
          state = state.copyWith(isOnline: false);
        }
      });
    } catch (e) {
      debugPrint('SyncService connectivity subscription error: $e');
    }

    // 4. Background periodic auto-sync timer (every 15 seconds)
    _periodicSyncTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      if (_isDisposed) return;
      if (pendingCount > 0 && !state.isSyncing) {
        final online = await checkConnection();
        if (online && pendingCount > 0 && !state.isSyncing) {
          syncPendingTransactions();
        }
      }
    });
  }

  /// Automatically schedules sync without blocking or waiting for user manual action
  void _scheduleAutoSync({Duration delay = const Duration(milliseconds: 400)}) {
    _debounceSyncTimer?.cancel();
    _debounceSyncTimer = Timer(delay, () async {
      if (_isDisposed || state.isSyncing || pendingCount == 0) return;
      final online = await checkConnection();
      if (online && pendingCount > 0 && !state.isSyncing) {
        syncPendingTransactions();
      }
    });
  }

  /// Actively checks whether the device has internet and can reach the backend.
  Future<bool> checkConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      final hasAdapter = results.isNotEmpty && !results.contains(ConnectivityResult.none);

      if (!hasAdapter) {
        state = state.copyWith(isOnline: false, pendingCount: pendingCount);
        return false;
      }

      // Check real server reachability
      final reachable = await _apiClient.checkReachability();
      state = state.copyWith(isOnline: reachable, pendingCount: pendingCount);
      return reachable;
    } catch (e) {
      debugPrint('checkConnection error: $e');
      return state.isOnline;
    }
  }

  /// Manually update online status when an API call succeeds or fails with network error.
  void setOnline(bool online) {
    if (state.isOnline != online) {
      state = state.copyWith(isOnline: online);
    }
    if (online && pendingCount > 0 && !state.isSyncing) {
      _scheduleAutoSync(delay: const Duration(milliseconds: 300));
    }
  }

  int get pendingCount => _pendingBox.length;

  /// Strings for the user's chosen app language (no BuildContext here).
  AppLocalizations get _l10n => lookupAppLocalizations(
      Locale(Hive.box(HiveBoxes.auth).get('locale', defaultValue: 'bn') as String));

  static final _rand = Random.secure();

  /// Generates a collection id. Create it BEFORE the first online attempt and
  /// put it in the payload as `local_id`: if the request times out after the
  /// server saved it, the queued retry carries the same id and is not re-posted.
  String newLocalId() {
    final userId = _apiClient.token?.hashCode.toRadixString(36) ?? 'anon';
    final rnd = List.generate(4, (_) => _rand.nextInt(1 << 32).toRadixString(36)).join();
    return '$userId-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-$rnd';
  }

  /// Returns list of all pending items with their storage keys
  List<Map<String, dynamic>> getPendingItems() {
    final list = <Map<String, dynamic>>[];
    for (final key in _pendingBox.keys) {
      final raw = _pendingBox.get(key);
      if (raw != null) {
        final map = Map<String, dynamic>.from(raw as Map);
        map['_key'] = key;
        list.add(map);
      }
    }
    return list;
  }

  /// Deletes a specific pending item from Hive box
  Future<void> removePendingItem(dynamic key) async {
    await _pendingBox.delete(key);
    state = state.copyWith(pendingCount: pendingCount);
  }

  Future<void> addToPending({
    required String endpoint,
    required Map<String, dynamic> data,
    String? title,
  }) async {
    await _pendingBox.add({
      // Globally unique id used by the server for idempotent (duplicate-safe) sync.
      'local_id': (data['local_id'] as String?) ?? newLocalId(),
      'endpoint': endpoint,
      'data': data,
      'title': title ?? 'Offline Transaction',
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'pending',
    });
    state = state.copyWith(pendingCount: pendingCount);
    // Auto-sync immediately without waiting for user action
    _scheduleAutoSync(delay: const Duration(milliseconds: 300));
  }

  /// Sync all pending transactions. First attempts backend /collection/sync batch,
  /// then falls back to individual endpoint calls.
  Future<SyncResult> syncPendingTransactions() async {
    if (state.isSyncing) {
      return SyncResult(
        synced: 0,
        failed: 0,
        message: _l10n.syncIsAlreadyInProgress,
      );
    }

    final keys = _pendingBox.keys.toList();
    if (keys.isEmpty) {
      state = state.copyWith(pendingCount: 0);
      return SyncResult(
        synced: 0,
        failed: 0,
        message: _l10n.noOfflineTransactionsToSync,
      );
    }

    // Verify connection before starting
    final online = await checkConnection();
    if (!online) {
      return SyncResult(
        synced: 0,
        failed: 0,
        message: _l10n.noInternetConnectionCheckYourConnection,
        isOffline: true,
      );
    }

    state = state.copyWith(isSyncing: true);
    int syncedCount = 0;
    int failedCount = 0;
    String? firstErrorMsg;

    try {
      // Step 1: Try Batch Sync via /collection/sync
      bool batchSuccess = false;
      try {
        final batchPayload = <Map<String, dynamic>>[];
        final keyMap = <String, dynamic>{};

        for (final key in keys) {
          final rawItem = _pendingBox.get(key);
          if (rawItem == null) continue;
          final item = Map<String, dynamic>.from(rawItem as Map);
          final data = Map<String, dynamic>.from(item['data'] ?? {});
          final endpoint = (item['endpoint'] as String? ?? '').toLowerCase();

          final localId = (item['local_id'] as String?) ??
              'legacy-$key-${item['timestamp'] ?? ''}';
          keyMap[localId] = key;

          final type = endpoint.contains('loan') || data.containsKey('loan_id') ? 'loan' : 'savings';
          final date = data['txn_date'] ??
              data['collection_date'] ??
              data['payment_date'] ??
              DateTime.now().toIso8601String().split('T')[0];

          batchPayload.add({
            'local_id': localId,
            'type': type,
            'amount': data['amount'],
            if (type == 'savings') 'account_id': data['account_id'],
            if (type == 'loan') 'loan_id': data['loan_id'],
            'txn_date': date,
            'collection_date': date,
            'payment_method': data['payment_method'] ?? 'cash',
            'notes': data['notes'] ?? item['title'],
          });
        }

        if (batchPayload.isNotEmpty) {
          final response = await _apiClient.dio.post(
            ApiEndpoints.collectionSync,
            data: {'collections': batchPayload},
          );

          if (response.statusCode == 200 && response.data is Map) {
            batchSuccess = true;
            final results = response.data['results'] as List? ?? [];
            for (final res in results) {
              if (res is Map) {
                final localId = res['local_id']?.toString();
                final key = keyMap[localId];
                final status = res['status']?.toString();
                if (status == 'success') {
                  if (key != null) await _pendingBox.delete(key);
                  syncedCount++;
                } else {
                  final err = (res['error'] ?? '').toString().toLowerCase();
                  if (err.contains('already collected') ||
                      err.contains('already deposited') ||
                      err.contains('already paid')) {
                    if (key != null) await _pendingBox.delete(key);
                    syncedCount++;
                  } else {
                    failedCount++;
                    firstErrorMsg ??= res['error']?.toString();
                  }
                }
              }
            }
          }
        }
      } on DioException catch (batchErr) {
        final code = batchErr.response?.statusCode;
        if (code == 404 || code == 405) {
          // Server has no batch endpoint: fall back to individual POSTs.
          debugPrint('Batch sync endpoint unavailable ($code), falling back to individual POSTs');
          batchSuccess = false;
        } else {
          // Timeout / connection drop / server error: the server may already have
          // committed some items. Do NOT replay individually (that would duplicate);
          // keep everything queued and retry the idempotent batch later.
          debugPrint('Batch sync failed, will retry later: $batchErr');
          return SyncResult(
            synced: 0,
            failed: keys.length,
            message: _l10n.syncNotCompletedYourTransactionsAre,
            isOffline: code == null,
          );
        }
      } catch (batchErr) {
        debugPrint('Batch sync parse error, will retry later: $batchErr');
        return SyncResult(
          synced: 0,
          failed: keys.length,
          message: _l10n.syncNotCompletedItWillBe,
        );
      }

      // Step 2: Fallback to individual POSTs if batch failed
      if (!batchSuccess) {
        for (final key in keys) {
          final rawItem = _pendingBox.get(key);
          if (rawItem == null) continue;
          final item = Map<String, dynamic>.from(rawItem as Map);

          try {
            final endpoint = item['endpoint'] as String?;
            final data = Map<String, dynamic>.from(item['data'] ?? {});

            final date = data['txn_date'] ??
                data['collection_date'] ??
                data['payment_date'] ??
                DateTime.now().toIso8601String().split('T')[0];
            data['txn_date'] = date;
            data['collection_date'] = date;
            data['payment_date'] = date;

            if (endpoint != null && endpoint.isNotEmpty) {
              await _apiClient.dio.post(endpoint, data: data);
              await _pendingBox.delete(key);
              syncedCount++;
            }
          } catch (e) {
            if (e is DioException) {
              debugPrint('Sync failed for item $key: [${e.response?.statusCode}] ${e.response?.data}');
              final errData = e.response?.data;
              final errMsg = errData is Map ? (errData['message'] ?? e.message) : e.message;
              final errStr = (errMsg ?? e.toString()).toLowerCase();

              if (errStr.contains('already collected') ||
                  errStr.contains('already deposited') ||
                  errStr.contains('already paid')) {
                // If it was already deposited/collected on server, safe to remove
                await _pendingBox.delete(key);
                syncedCount++;
              } else if (e.type == DioExceptionType.connectionError ||
                  e.type == DioExceptionType.connectionTimeout) {
                // Network dropped mid-batch: mark offline and stop
                state = state.copyWith(isOnline: false);
                firstErrorMsg ??= _l10n.lostConnectionToTheServer;
                break;
              } else {
                // Validation error or area restriction: count failure and continue with other items!
                failedCount++;
                firstErrorMsg ??= errMsg?.toString();
              }
            } else {
              debugPrint('Sync failed for item $key: $e');
              failedCount++;
              firstErrorMsg ??= e.toString();
            }
          }
        }
      }
    } finally {
      final remaining = pendingCount;
      String summaryMsg;
      if (syncedCount > 0 && failedCount == 0) {
        summaryMsg = _l10n.syncedcountCollectionsSyncedSuccessfully(syncedCount);
      } else if (syncedCount > 0 && failedCount > 0) {
        summaryMsg = _l10n.syncedcountSyncedFailedcountFailedValue(syncedCount, failedCount, firstErrorMsg ?? _l10n.errorGeneric);
      } else if (failedCount > 0) {
        summaryMsg = _l10n.syncFailedValue(firstErrorMsg ?? _l10n.serverErrorGeneric);
      } else {
        summaryMsg = _l10n.syncToTheServerCompleted;
      }

      state = state.copyWith(
        isSyncing: false,
        pendingCount: remaining,
        lastSyncTime: DateTime.now(),
        lastMessage: summaryMsg,
      );
    }

    String finalMessage;
    if (syncedCount > 0 && failedCount == 0) {
      finalMessage = _l10n.syncedcountCollectionsSyncedSuccessfully(syncedCount);
    } else if (syncedCount > 0 && failedCount > 0) {
      finalMessage = _l10n.syncedcountSyncedFailedcountFailedFirsterrormsg(syncedCount, failedCount, firstErrorMsg ?? '');
    } else if (failedCount > 0) {
      finalMessage = _l10n.syncFailedValue(firstErrorMsg ?? _l10n.serverErrorGeneric);
    } else {
      finalMessage = _l10n.nothingFoundToSync;
    }

    return SyncResult(
      synced: syncedCount,
      failed: failedCount,
      message: finalMessage,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _connectivitySub?.cancel();
    _periodicSyncTimer?.cancel();
    _debounceSyncTimer?.cancel();
    super.dispose();
  }
}

final syncServiceProvider = StateNotifierProvider<SyncService, SyncStatusState>((ref) {
  final apiClient = ref.read(apiClientProvider);
  return SyncService(apiClient);
});
