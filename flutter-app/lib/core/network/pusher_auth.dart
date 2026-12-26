import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_service.dart';

/// Authorizes a Pusher private/presence channel and returns a **string-only**
/// map, or `null` when authorization fails.
///
/// The iOS side of `pusher_channels_flutter` force-unwraps `auth` and casts the
/// Dart reply to `[String: String]`. An empty map, a missing `auth` key or any
/// null/non-string value crashes the app. Returning `null` tells the native
/// layer to reject the subscription cleanly instead.
Future<Map<String, String>?> pusherAuthorize(
  String? channelName,
  String socketId, {
  String? token,
  http.Client? client,
}) async {
  final authToken = token ?? ApiService.token;
  if (authToken == null || authToken.isEmpty) {
    debugPrint('Pusher auth skipped: no saved token for $channelName');
    return null;
  }

  final ownClient = client == null;
  final httpClient = client ?? http.Client();
  try {
    final resp = await httpClient.post(
      Uri.parse(ApiConfig.pusherAuthEndpoint),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'channel_name': channelName, 'socket_id': socketId}),
    );
    if (resp.statusCode != 200) {
      debugPrint(
          'Pusher auth failed: HTTP ${resp.statusCode} for $channelName');
      return null;
    }

    final decoded = jsonDecode(resp.body);
    if (decoded is! Map) {
      debugPrint('Pusher auth failed: invalid body for $channelName');
      return null;
    }
    final auth = decoded['auth'];
    if (auth is! String || auth.isEmpty) {
      debugPrint('Pusher auth failed: missing auth for $channelName');
      return null;
    }

    final safe = <String, String>{'auth': auth};
    final channelData = decoded['channel_data'];
    if (channelData is String) safe['channel_data'] = channelData;
    final sharedSecret = decoded['shared_secret'];
    if (sharedSecret is String) safe['shared_secret'] = sharedSecret;
    return safe;
  } catch (e) {
    debugPrint('Pusher auth failed: $e');
    return null;
  } finally {
    if (ownClient) httpClient.close();
  }
}
