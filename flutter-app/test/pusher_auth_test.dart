import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:medcin_app/core/network/pusher_auth.dart';

void main() {
  const token = 'test-token';
  const channel = 'private-chat.42';
  const socketId = '123.456';

  test('returns a string-only map when auth succeeds', () async {
    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer $token');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['channel_name'], channel);
      expect(body['socket_id'], socketId);
      return Response(
        jsonEncode({
          'auth': 'app-key:signature',
          'channel_data': '{"user_id":"42"}',
        }),
        200,
      );
    });

    final result = await pusherAuthorize(channel, socketId,
        token: token, client: client);
    expect(result, {
      'auth': 'app-key:signature',
      'channel_data': '{"user_id":"42"}',
    });
  });

  test('returns null when the auth response has no auth key', () async {
    final client = MockClient((_) async => Response(jsonEncode({'error': 'x'}), 200));
    expect(
      await pusherAuthorize(channel, socketId, token: token, client: client),
      isNull,
    );
  });

  test('returns null when auth is not a non-empty string', () async {
    final client =
        MockClient((_) async => Response(jsonEncode({'auth': 123}), 200));
    expect(
      await pusherAuthorize(channel, socketId, token: token, client: client),
      isNull,
    );
  });

  test('drops non-string fields but keeps a valid auth', () async {
    final client = MockClient((_) async => Response(
          jsonEncode({'auth': 'app-key:signature', 'extra': 7, 'nil': null}),
          200,
        ));
    expect(
      await pusherAuthorize(channel, socketId, token: token, client: client),
      {'auth': 'app-key:signature'},
    );
  });

  test('returns null on HTTP 401/403', () async {
    final client = MockClient((_) async => Response('Unauthenticated', 401));
    expect(
      await pusherAuthorize(channel, socketId, token: token, client: client),
      isNull,
    );
  });

  test('returns null on invalid JSON or network failure', () async {
    final badJson = MockClient((_) async => Response('<html>', 200));
    expect(
      await pusherAuthorize(channel, socketId, token: token, client: badJson),
      isNull,
    );
    final failing = MockClient((_) async => throw Exception('offline'));
    expect(
      await pusherAuthorize(channel, socketId, token: token, client: failing),
      isNull,
    );
  });

  test('returns null when there is no token', () async {
    final client = MockClient((_) async => Response(jsonEncode({'auth': 'x'}), 200));
    expect(
      await pusherAuthorize(channel, socketId, token: '', client: client),
      isNull,
    );
  });
}
