import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/offline/hive_boxes.dart';
import '../auth/auth_provider.dart';

final dashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.read(apiClientProvider);
  final box = Hive.box(HiveBoxes.dashboard);
  try {
    final response = await api.dio.get(ApiEndpoints.dashboard);
    await box.put('summary', response.data);
    return response.data;
  } catch (e) {
    final cached = box.get('summary');
    if (cached != null) {
      return Map<String, dynamic>.from(cached);
    }
    if (e is DioException) {
      final msg = e.response?.data is Map ? (e.response!.data['message'] ?? e.message) : e.message;
      throw Exception(msg ?? 'Dashboard failed to load');
    }
    throw Exception('Dashboard failed to load: $e');
  }
});
