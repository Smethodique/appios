import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/errors/api_exception.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/core/storage/token_storage.dart';

class _CachedJsonResponse {
  final String etag;
  final dynamic data;

  const _CachedJsonResponse({required this.etag, required this.data});
}

class ApiService {
  static String? _token;
  static String? _roleSlug;
  static String? _meName;
  static int? _meId;
  static bool _initialized = false;
  static Future<void> Function()? _sessionExpiredHandler;

  /// Timers should skip work while the app is not in the foreground.
  static bool isAppActive = true;

  /// 55–65s instead of exactly 60s, so devices do not poll in lockstep.
  static Duration pollInterval() =>
      Duration(seconds: 55 + Random().nextInt(11));

  /// Conditional GET cache. The API sends ETags; the app reuses its last
  /// successful body when the server answers 304 Not Modified.
  static final Map<String, _CachedJsonResponse> _conditionalGetCache = {};

  /// Coalesces identical GETs started by a timer and a manual refresh.
  static final Map<String, Future<dynamic>> _inflightGets = {};

  static String? get token => _token;
  static String? get roleSlug => _roleSlug;
  static bool get isDoctor => _roleSlug == 'medecin';
  static String get meName => _meName ?? '';
  static int? get meId => _meId;
  static bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  static void setRoleFromUser(dynamic user) {
    if (user is Map) {
      _meName = user['name']?.toString();
      _meId = (user['id'] as num?)?.toInt();
      final role = user['role'];
      if (role is Map) _roleSlug = role['slug']?.toString();
    }
  }

  static Future<void> init() async {
    if (_initialized) return;
    _token = await TokenStorage.readToken();

    ApiClient.instance.init(
      tokenReader: () => _token,
      onTokenRefreshed: _applyToken,
      onSessionExpired: _expireSession,
    );
    _initialized = true;
  }

  static Future<void> _applyToken(String token) async {
    _token = token;
    _clearHttpCache();
    await TokenStorage.writeToken(token);
  }

  static Future<void> setToken(String token) async {
    _token = token;
    _clearHttpCache();
    await TokenStorage.writeToken(token);
  }

  static Future<void> clearToken() async {
    _token = null;
    _clearHttpCache();
    await TokenStorage.deleteToken();
  }

  static Future<void> cacheCredentials(String email, String password) async {
    await TokenStorage.saveCredentials(email, password);
  }

  static Future<void> _expireSession() async {
    await clearToken();
    await TokenStorage.clearCredentials();
    final handler = _sessionExpiredHandler;
    if (handler != null) {
      try {
        await handler();
      } catch (_) {}
    }
  }

  static void setSessionExpiredHandler(Future<void> Function() handler) {
    _sessionExpiredHandler = handler;
  }

  static Future<void> refreshUser() async {
    final me = await get(ApiConfig.userEndpoint);
    setRoleFromUser(me);
  }

  static Future<dynamic> get(String endpoint,
      {Map<String, String>? queryParams}) {
    final key = _getCacheKey(endpoint, queryParams);

    final inflight = _inflightGets[key];
    if (inflight != null) return inflight;

    final cached = _conditionalGetCache[key];
    final options = Options(
      headers: cached == null
          ? <String, dynamic>{}
          : <String, dynamic>{'If-None-Match': cached.etag},
    );

    final future = _runGet(
      () => ApiClient.instance.dio.get<dynamic>(
            endpoint,
            queryParameters: queryParams,
            options: options,
          ),
      cacheKey: key,
      cached: cached,
    );

    final tracked = future.whenComplete(() {
      _inflightGets.remove(key);
    });
    _inflightGets[key] = tracked;
    return tracked;
  }

  static Future<dynamic> post(String endpoint,
      {Map<String, dynamic>? body, bool isForm = false}) {
    return _run(() => ApiClient.instance.dio.post<dynamic>(
          endpoint,
          data: body,
          options: Options(contentType: isForm ? Headers.formUrlEncodedContentType : Headers.jsonContentType),
        ));
  }

  static Future<dynamic> patch(String endpoint,
      {Map<String, dynamic>? body}) {
    return _run(() => ApiClient.instance.dio.patch<dynamic>(endpoint, data: body));
  }

  static Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) {
    return _run(() => ApiClient.instance.dio.put<dynamic>(endpoint, data: body));
  }

  static Future<dynamic> delete(String endpoint) {
    return _run(() => ApiClient.instance.dio.delete<dynamic>(endpoint));
  }

  static Future<Uint8List> downloadBytes(String endpoint) async {
    try {
      final response = await ApiClient.instance.dio.get<List<int>>(
        endpoint,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?.toString() ?? 'Téléchargement impossible',
        statusCode: e.response?.statusCode ?? 0,
      );
    }
  }

  static Future<dynamic> postMultipart(
    String endpoint, {
    required MultipartFile file,
    Map<String, dynamic>? fields,
  }) {
    final form = FormData();
    fields?.forEach((key, value) => form.fields.add(MapEntry(key, value.toString())));
    form.files.add(MapEntry('file', file));
    // Let Dio add the multipart boundary itself; forcing the bare
    // "multipart/form-data" header makes Laravel reject the file.
    return _run(
      () => ApiClient.instance.dio.post<dynamic>(endpoint, data: form),
    );
  }

  static Future<dynamic> _runGet(
    Future<Response<dynamic>> Function() call, {
    required String cacheKey,
    required _CachedJsonResponse? cached,
  }) async {
    try {
      final response = await call();

      if (response.statusCode == 304) {
        if (cached != null) return cached.data;
        // Defensive: a 304 without a local copy is unusable. Repeat normally.
        final retry = await call();
        return retry.data;
      }

      final etag = response.headers.value('etag');
      if (etag != null && etag.isNotEmpty) {
        if (_conditionalGetCache.length >= 200) {
          _conditionalGetCache.clear();
        }
        _conditionalGetCache[cacheKey] =
            _CachedJsonResponse(etag: etag, data: response.data);
      } else {
        _conditionalGetCache.remove(cacheKey);
      }

      return response.data;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on TimeoutException {
      throw ApiException(
          message: 'Le serveur met trop de temps à répondre.', statusCode: 0);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Erreur inattendue ($e)', statusCode: 0);
    }
  }

  static Future<dynamic> _run(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on TimeoutException {
      throw ApiException(
          message: 'Le serveur met trop de temps à répondre.', statusCode: 0);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Erreur inattendue ($e)', statusCode: 0);
    }
  }

  static ApiException _mapDioException(DioException e) {
    final data = e.response?.data;
    String message = 'Une erreur est survenue';
    String? code;
    Map<String, List<String>> errors = {};
    if (data is Map) {
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          final field = key.toString();
          errors[field] = value is List
              ? value.map((i) => i.toString()).toList()
              : [value.toString()];
        });
      }
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        message = data['message'] as String;
      }
      if (data['code'] is String && (data['code'] as String).isNotEmpty) {
        code = data['code'] as String;
      }
    } else if (data is String && data.isNotEmpty) {
      message = data;
    }
    if (errors.isNotEmpty && message == 'The given data was invalid.') {
      message = errors.values.expand((v) => v).first;
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Le serveur met trop de temps à répondre.';
        break;
      case DioExceptionType.connectionError:
        message = 'Impossible de joindre le serveur.';
        break;
      default:
        break;
    }
    return ApiException(
        message: message,
        statusCode: e.response?.statusCode ?? 0,
        errors: errors,
        code: code);
  }

  static String _getCacheKey(String endpoint, Map<String, String>? queryParams) {
    final entries = queryParams?.entries.toList();
    entries?.sort((a, b) => a.key.compareTo(b.key));
    final encoded = jsonEncode(
        entries?.map((e) => [e.key, e.value]).toList() ?? const <List<String>>[]);
    return '$endpoint|$encoded|${_token ?? 'guest'}';
  }

  static void _clearHttpCache() {
    _conditionalGetCache.clear();
    _inflightGets.clear();
  }
}
