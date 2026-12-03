import 'dart:async';
import 'dart:io';

import 'package:atlas_trips/core/api/api_client.dart';
import 'package:atlas_trips/core/api/api_exception.dart';
import 'package:atlas_trips/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemoryStore extends SecureStore {
  String? token;
  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String v) async => token = v;
}

void main() {
  for (final (status, matcher) in [
    (401, isA<UnauthorizedException>()),
    (404, isA<NotFoundException>()),
    (422, isA<ClientException>()),
    (503, isA<ServerException>()),
  ]) {
    test('HTTP $status checked before decoding', () async {
      final api = ApiClient(
        MockClient((_) async => http.Response('not JSON', status)),
        host: 'test.local',
      );
      await expectLater(api.request('GET', '/trips'), throwsA(matcher));
    });
  }
  test('SocketException maps to NoConnection', () async {
    final api = ApiClient(
      MockClient((_) async => throw const SocketException('down')),
      host: 'test.local',
    );
    await expectLater(
      api.request('GET', '/trips'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  testWidgets('unanswered request times out after ten virtual seconds', (
    tester,
  ) async {
    final api = ApiClient(
      MockClient((_) => Completer<http.Response>().future),
      host: 'test.local',
    );
    final pending = expectLater(
      api.request('GET', '/trips'),
      throwsA(isA<NoConnectionException>()),
    );
    await tester.pump(const Duration(seconds: 10));
    await pending;
  });
  test('malformed JSON maps to BadResponse', () async {
    final api = ApiClient(
      MockClient((_) async => http.Response('broken', 200)),
      host: 'test.local',
    );
    await expectLater(
      api.request('GET', '/trips'),
      throwsA(isA<BadResponseException>()),
    );
  });
  test(
    'login omits token; authenticated endpoint reads bearer from store',
    () async {
      final store = MemoryStore()..token = 'old';
      final api = ApiClient(
        MockClient((r) async {
          if (r.url.path == '/session') {
            expect(r.headers['Authorization'], isNull);
            return http.Response('{"token":"new"}', 200);
          }
          expect(r.headers['Authorization'], 'Bearer new');
          return http.Response('[]', 200);
        }),
        host: 'test.local',
        store: store,
      );
      await api.signIn('demo@example.org', 'demo-pass');
      await api.request('GET', '/trips');
    },
  );
}
