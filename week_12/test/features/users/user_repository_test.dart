import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  HttpUserRepository makeRepo(MockClient client) {
    const store = SecureStore(FlutterSecureStorage());
    final api = ApiClient(client, store);
    return HttpUserRepository(api, UsersCache());
  }

  group('HttpUserRepository', () {
    test('maps 404 response to NotFoundException', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"gone"}', 404),
      );
      final repo = makeRepo(client);

      expect(() => repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('maps 500 response to ServerException', () async {
      final client = MockClient(
        (_) async => http.Response('Server error', 500),
      );
      final repo = makeRepo(client);

      expect(() => repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('maps SocketException to NoConnectionException', () async {
      final client = MockClient(
        (_) async => throw const SocketException('down'),
      );
      final repo = makeRepo(client);

      expect(() => repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
    test('maps invalid lat type to BadResponseException', () async {
      const brokenUserJson = '''
      {
        "id": 1,
        "name": "Leanne Graham",
        "username": "Bret",
        "email": "Sincere@april.biz",
        "address": {
          "street": "Kulas Light",
          "suite": "Apt. 556",
          "city": "Gwenborough",
          "zipcode": "92998-3874",
          "geo": { "lat": -37.3159, "lng": "81.1496" }
        },
        "phone": "1-770-736-8031",
        "website": "hildegard.org",
        "company": {
          "name": "Romaguera-Crona",
          "catchPhrase": "Multi-layered",
          "bs": "e-markets"
        }
      }
      ''';
      final client = MockClient(
        (_) async => http.Response(brokenUserJson, 200),
      );
      final repo = makeRepo(client);

      expect(() => repo.getById(1), throwsA(isA<BadResponseException>()));
    });
  });
}
