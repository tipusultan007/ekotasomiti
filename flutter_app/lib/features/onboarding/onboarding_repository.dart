import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_endpoints.dart';
import '../../features/auth/auth_provider.dart';

class OnboardingNomineeGroup {
  final TextEditingController name = TextEditingController();
  final TextEditingController relationship = TextEditingController();
  final TextEditingController nid = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController percentage = TextEditingController(text: '100');

  void dispose() {
    name.dispose();
    relationship.dispose();
    nid.dispose();
    mobile.dispose();
    percentage.dispose();
  }
}

class OnboardingGuarantorGroup {
  final TextEditingController name = TextEditingController();
  final TextEditingController relationship = TextEditingController();
  final TextEditingController nid = TextEditingController();
  final TextEditingController mobile = TextEditingController();

  void dispose() {
    name.dispose();
    relationship.dispose();
    nid.dispose();
    mobile.dispose();
  }
}

class OnboardingRepository {
  final Ref _ref;
  OnboardingRepository(this._ref);

  Future<Response<dynamic>> submit(FormData formData) {
    final api = _ref.read(apiClientProvider);
    return api.dio.post(ApiEndpoints.onboarding, data: formData);
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref),
);
