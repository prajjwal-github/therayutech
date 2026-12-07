import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/services/api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // In-memory secure storage so headersWithToken() works without platform channels.
    FlutterSecureStorage.setMockInitialValues({'accessToken': 'test-token'});
  });

  group('ApiService.createPatientProfile', () {
    test('POSTs to create-profile with auth header and JSON body, returns 201',
        () async {
      late http.Request captured;
      final mock = MockClient((req) async {
        captured = req;
        return http.Response('User profile created successfully', 201);
      });
      final service = ApiService(client: mock);

      const data = UserProfileData(
        firstName: 'Asha',
        lastName: 'Rao',
        gender: 'FEMALE',
        bloodGroup: 'O+',
        heightCm: 165,
        weightKg: 58,
      );

      final res = await service.createPatientProfile(data);

      expect(res.statusCode, 201);
      expect(captured.method, 'POST');
      expect(captured.url.path, endsWith('/api/user/create-profile'));
      expect(captured.headers['Authorization'], 'Bearer test-token');
      expect(captured.headers['Content-Type'], contains('application/json'));
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['firstName'], 'Asha');
      expect(body['sex'], 'FEMALE');
      expect(body['height'], 165);
    });

    test('throws ApiException on network failure (ClientException)', () async {
      final mock = MockClient((req) async => throw http.ClientException('boom'));
      final service = ApiService(client: mock);

      expect(
        () => service.createPatientProfile(const UserProfileData(firstName: 'X')),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('ApiService.patchUserProfile', () {
    test('PATCHes to /api/user/{id}/profile with the updated fields', () async {
      late http.Request captured;
      final mock = MockClient((req) async {
        captured = req;
        return http.Response('', 200);
      });
      final service = ApiService(client: mock);

      const data = UserProfileData(
        firstName: 'Asha',
        bloodGroup: 'AB+',
        pincode: '560038',
        cityId: 7,
      );

      final res = await service.patchUserProfile(42, data);

      expect(res.statusCode, 200);
      expect(captured.method, 'PATCH');
      expect(captured.url.path, endsWith('/api/user/42/profile'));
      expect(captured.headers['Authorization'], 'Bearer test-token');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['bloodGroup'], 'AB+');
      expect((body['address'] as Map)['pincode'], '560038');
      expect((body['address'] as Map)['cityId'], 7);
    });
  });

  group('ApiService.getUserProfile', () {
    test('GETs /api/user/{id} and decodes the JSON body', () async {
      final mock = MockClient((req) async {
        expect(req.method, 'GET');
        expect(req.url.path, endsWith('/api/user/42'));
        return http.Response(
          jsonEncode({
            'id': 42,
            'firstName': 'Asha',
            'bloodGroup': 'O+',
            'address': {'pincode': '560038', 'cityId': 7},
          }),
          200,
        );
      });
      final service = ApiService(client: mock);

      final profile = await service.getUserProfile(42);

      expect(profile['id'], 42);
      expect(profile['firstName'], 'Asha');
      expect(profile['bloodGroup'], 'O+');
      expect((profile['address'] as Map)['pincode'], '560038');
    });

    test('throws ApiException with status code on 404', () async {
      final mock = MockClient(
        (req) async => http.Response(jsonEncode({'message': 'not found'}), 404),
      );
      final service = ApiService(client: mock);

      expect(
        () => service.getUserProfile(999),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });
  });
}
