import 'package:ekota_somiti/core/api/api_endpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ApiEndpoints default production host is configured', () {
    expect(ApiEndpoints.host, isNotEmpty);
    expect(ApiEndpoints.baseUrl, endsWith('/api'));
    expect(() => ApiEndpoints.assertConfigured(), returnsNormally);
  });
}
