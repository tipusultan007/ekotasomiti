import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/offline/hive_boxes.dart';
import '../auth/auth_provider.dart';

class ReportDateFilter {
  final String dateFrom;
  final String dateTo;
  final String? extra;

  const ReportDateFilter({
    required this.dateFrom,
    required this.dateTo,
    this.extra,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportDateFilter &&
          runtimeType == other.runtimeType &&
          dateFrom == other.dateFrom &&
          dateTo == other.dateTo &&
          extra == other.extra;

  @override
  int get hashCode => Object.hash(dateFrom, dateTo, extra);
}

Future<Map<String, dynamic>> _fetchCachedReport(
  Ref ref,
  String endpoint,
  String cacheKey, {
  Map<String, dynamic>? queryParameters,
}) async {
  final api = ref.read(apiClientProvider);
  final box = Hive.box(HiveBoxes.offlineCache);
  try {
    final response = await api.dio.get(endpoint, queryParameters: queryParameters);
    final data = Map<String, dynamic>.from(response.data as Map);
    await box.put(cacheKey, data);
    return data;
  } catch (e) {
    final cached = box.get(cacheKey);
    if (cached != null) return Map<String, dynamic>.from(cached as Map);
    rethrow;
  }
}

final summaryReportProvider =
    FutureProvider.family<Map<String, dynamic>, ReportDateFilter>((ref, filter) {
  return _fetchCachedReport(
    ref,
    ApiEndpoints.reportsSummary,
    'report_summary_${filter.dateFrom}_${filter.dateTo}',
    queryParameters: {'date_from': filter.dateFrom, 'date_to': filter.dateTo},
  );
});

final savingsReportProvider =
    FutureProvider.family<Map<String, dynamic>, ReportDateFilter>((ref, filter) {
  return _fetchCachedReport(
    ref,
    ApiEndpoints.reportsSavings,
    'report_savings_${filter.dateFrom}_${filter.dateTo}',
    queryParameters: {'date_from': filter.dateFrom, 'date_to': filter.dateTo},
  );
});

final loansReportProvider =
    FutureProvider.family<Map<String, dynamic>, ReportDateFilter>((ref, filter) {
  return _fetchCachedReport(
    ref,
    ApiEndpoints.reportsLoans,
    'report_loans_${filter.dateFrom}_${filter.dateTo}',
    queryParameters: {'date_from': filter.dateFrom, 'date_to': filter.dateTo},
  );
});

final membersReportProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, statusAndQuery) {
  final parts = statusAndQuery.split('|');
  final status = parts.isNotEmpty ? parts[0] : '';
  final search = parts.length > 1 ? parts[1] : '';
  final page = parts.length > 2 ? parts[2] : '1';
  return _fetchCachedReport(
    ref,
    ApiEndpoints.reportsMembers,
    'report_members_${status}_${search}_$page',
    queryParameters: {
      if (status.isNotEmpty) 'status': status,
      if (search.isNotEmpty) 'search': search,
      'page': page,
    },
  );
});

final areasReportProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return _fetchCachedReport(ref, ApiEndpoints.reportsAreas, 'report_areas');
});

final officersReportProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return _fetchCachedReport(ref, ApiEndpoints.reportsOfficers, 'report_officers');
});

final cashReportProvider =
    FutureProvider.family<Map<String, dynamic>, ReportDateFilter>((ref, filter) {
  return _fetchCachedReport(
    ref,
    ApiEndpoints.reportsCash,
    'report_cash_${filter.dateFrom}_${filter.dateTo}',
    queryParameters: {'date_from': filter.dateFrom, 'date_to': filter.dateTo},
  );
});

final sheetReportProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, key) {
  final parts = key.split('|');
  final month = parts[0];
  final type = parts.length > 1 ? parts[1] : 'savings';
  final frequency = parts.length > 2 ? parts[2] : 'daily';
  return _fetchCachedReport(
    ref,
    ApiEndpoints.reportsSheet,
    'report_sheet_${month}_${type}_$frequency',
    queryParameters: {'month': month, 'type': type, 'frequency': frequency},
  );
});
