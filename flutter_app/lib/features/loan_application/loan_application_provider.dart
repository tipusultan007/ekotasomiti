import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/models/loan.dart';
import '../../features/auth/auth_provider.dart';

final loanProductsProvider = FutureProvider<List<LoanProduct>>((ref) async {
  final api = ref.read(apiClientProvider);
  try {
    final response = await api.dio.get(ApiEndpoints.loanProducts);
    final rawData = (response.data as List?) ?? [];
    return rawData.map((p) => LoanProduct.fromJson(Map<String, dynamic>.from(p as Map))).toList();
  } catch (e) {
    debugPrint('loanProductsProvider error: $e');
    return [];
  }
});

final membersSearchQueryProvider = StateProvider<String>((ref) => '');

final membersSearchProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final search = ref.watch(membersSearchQueryProvider);
  if (search.trim().isEmpty) return [];
  final api = ref.read(apiClientProvider);
  try {
    final response = await api.dio.get(
      ApiEndpoints.members,
      queryParameters: {'search': search, 'per_page': '20', 'status': 'active'},
    );
    final rawData = (response.data['data'] as List?) ?? [];
    return rawData.map((m) => Map<String, dynamic>.from(m as Map)).toList();
  } catch (e) {
    return [];
  }
});

class LoanApplicationRepository {
  final Ref _ref;
  LoanApplicationRepository(this._ref);

  Future<Map<String, dynamic>> fetchMember(int memberId) async {
    final api = _ref.read(apiClientProvider);
    final response = await api.dio.get('${ApiEndpoints.members}/$memberId');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Response<dynamic>> submit(FormData formData) {
    final api = _ref.read(apiClientProvider);
    return api.dio.post(ApiEndpoints.loanApplications, data: formData);
  }
}

final loanApplicationRepositoryProvider = Provider<LoanApplicationRepository>(
  (ref) => LoanApplicationRepository(ref),
);

class GuarantorFieldGroup {
  final TextEditingController name = TextEditingController();
  final TextEditingController relation = TextEditingController();
  final TextEditingController nid = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController address = TextEditingController();

  void dispose() {
    name.dispose();
    relation.dispose();
    nid.dispose();
    mobile.dispose();
    address.dispose();
  }

  Map<String, dynamic> toMap() => {
        'name': name.text.trim(),
        if (relation.text.trim().isNotEmpty) 'relationship': relation.text.trim(),
        if (nid.text.trim().isNotEmpty) 'nid': nid.text.trim(),
        if (mobile.text.trim().isNotEmpty) 'mobile': mobile.text.trim(),
        if (address.text.trim().isNotEmpty) 'address': address.text.trim(),
      };
}

class DocumentFieldGroup {
  String type = 'nid';
  final TextEditingController title = TextEditingController();
  XFile? file;

  void dispose() {
    title.dispose();
  }
}
