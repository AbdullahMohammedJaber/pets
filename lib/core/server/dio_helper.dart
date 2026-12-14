import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pets/core/data/response/auth/auth_response.dart';
import 'package:pets/core/server/network.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/managment/auth/helper_auth.dart';

import 'header.dart';

/// HTTP client for the Pets backend.
///
/// Successful responses use the envelope
/// `{success, message_Ar, message_En, statusCode, data}`; [converter] receives
/// the whole decoded body. Validation errors come back as ASP.NET
/// `ProblemDetails` (`{title, status, errors: {field: [..]}}`).
class DioClient {
  late final Dio _dio;

  /// Called after the session can't be renewed and was cleared, e.g. to send
  /// the user back to the login page: `DioClient.onSessionExpired = () =>
  /// toRemoveAll(const LoginPage());` in `main`.
  static void Function()? onSessionExpired;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiService.domain,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        // Only the fixed headers; the token/language are added per request
        // by the interceptor below, so a stale token never lingers here.
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        responseType: ResponseType.json,

        validateStatus: (status) => status != null && status < 500,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers.remove('Authorization');
          options.headers.addAll(ApiHeaders.requestHeaders);
          handler.next(options);
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        responseUrl: false,
        responseHeader: false,

        requestUrl: true,
        error: true,
        requestHeader: true,
      ),
    );
  }

  /// =======================
  /// Generic Request
  /// =======================
  Future<ApiResult<T>> request<T>({
    required String path,
    required String method,
    T Function(dynamic json)? converter,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Map<String, dynamic>? headers,
    bool isMultipart = false,
    List<File>? files,
    Map<String, File>? namedFiles,
    String fileFieldName = 'files',
    String? debugLogLabel,

    CancelToken? cancelToken,
    bool isRetryAfterRefresh = false,
  }) async {
    if (!await NetworkManager.hasInternetConnection()) {
      return ApiResult.noInternet(message: 'general.no_internet'.tr());
    }

    try {
      _debugLog(debugLogLabel, '''
==================== REQUEST START ====================
baseUrl: ${_dio.options.baseUrl}
path: $path
method: $method
queryParameters: $queryParameters
headers: ${headers ?? {..._dio.options.headers, ...ApiHeaders.requestHeaders}}
isMultipart: $isMultipart
fileFieldName: $fileFieldName
namedFilesKeys: ${namedFiles?.keys.toList()}
filesCount: ${files?.length ?? 0}
requestRawData: ${_valueToDebugString(data)}
=======================================================''');

      final body = await _buildBody(
        data: data,
        isMultipart: isMultipart,
        files: files,
        namedFiles: namedFiles,
        fileFieldName: fileFieldName,
      );

      _debugLog(debugLogLabel, '''
==================== BODY READY ====================
bodyType: ${body.runtimeType}
body: ${_bodyToDebugString(body)}
====================================================''');

      final response = await _dio.request(
        path,
        data: body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          headers: headers,
          contentType: isMultipart ? 'multipart/form-data' : null,
        ),
      );
      _debugLog(debugLogLabel, '''
==================== FULL RESPONSE ====================
responseStatusCode: ${response.statusCode}
responseStatusMessage: ${response.statusMessage}
responseRealUri: ${response.realUri}
responseHeaders: ${response.headers.map}
responseData: ${_valueToDebugString(response.data)}
=======================================================''');

      final json = response.data;
      final statusCode = response.statusCode;
      final isOk =
          statusCode != null &&
          statusCode >= 200 &&
          statusCode < 300 &&
          !(json is Map && json['success'] == false);

      if (isOk) {
        final result = converter != null ? converter(json) : json as T;

        return ApiResult.success(
          result,
          statusCode: json is Map ? json['statusCode'] : statusCode,
          message: _extractMessage(json),
        );
      }
      // Only an expired/invalid session matters here; a 401 from e.g. a
      // wrong-password login attempt is just a failed request. Try to renew
      // the access token once and replay the request before giving up.
      if (statusCode == 401 && HelperAuth.isLoggedIn) {
        if (!isRetryAfterRefresh &&
            path != ApiService.refreshToken &&
            await _refreshSession()) {
          return request<T>(
            path: path,
            method: method,
            converter: converter,
            queryParameters: queryParameters,
            data: data,
            headers: headers,
            isMultipart: isMultipart,
            files: files,
            namedFiles: namedFiles,
            fileFieldName: fileFieldName,
            debugLogLabel: debugLogLabel,
            cancelToken: cancelToken,
            isRetryAfterRefresh: true,
          );
        }
        await HelperAuth.logout();
        onSessionExpired?.call();
      }
      return ApiResult.failed(
        message: _extractMessage(json),
        statusCode:
            json is Map ? (json['statusCode'] ?? statusCode) : statusCode,
        data: json,
      );
    } on DioException catch (e) {
      _debugLog(debugLogLabel, '''
==================== DIO EXCEPTION ====================
type: ${e.type}
message: ${e.message}
responseStatusCode: ${e.response?.statusCode}
responseStatusMessage: ${e.response?.statusMessage}
responseRealUri: ${e.response?.realUri}
responseHeaders: ${e.response?.headers.map}
responseData: ${_valueToDebugString(e.response?.data)}
=======================================================''');
      if (CancelToken.isCancel(e)) {
        return ApiResult.failed(message: 'Request canceled');
      }

      return ApiResult.failed(
        message: _extractMessage(e.response?.data),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      _debugLog(debugLogLabel, '''
==================== UNEXPECTED ERROR ====================
error: $e
==========================================================''');
      return ApiResult.failed(message: 'Unexpected error', statusCode: 501);
    }
  }

  /// In-flight refresh shared by every client, so parallel 401s trigger a
  /// single `Auth/refresh-token` call.
  static Future<bool>? _refreshing;

  Future<bool> _refreshSession() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final refreshToken = HelperAuth.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final response = await _dio.post(
        ApiService.refreshToken,
        data: {'token': refreshToken},
      );
      final json = response.data;
      final ok =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300 &&
          json is Map<String, dynamic> &&
          json['success'] != false;
      if (!ok) return false;

      final auth = AuthResponse.fromJson(json);
      if (auth.accessToken == null || auth.accessToken!.isEmpty) return false;
      await HelperAuth.updateTokens(auth);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Picks the English message from the backend envelope (the app is English
  /// only), or the field errors / title from an ASP.NET ProblemDetails body.
  dynamic _extractMessage(dynamic json) {
    if (json is! Map) return null;

    final en = json['message_En'];
    final localized =
        (en != null && '$en'.isNotEmpty) ? en : json['message_Ar'];
    if (localized != null && '$localized'.isNotEmpty) return localized;

    if (json['errors'] is Map && (json['errors'] as Map).isNotEmpty) {
      return json['errors'];
    }
    return json['message'] ?? json['title'];
  }

  /// =======================
  /// Multipart Helper
  /// =======================
  Future<dynamic> _buildBody({
    dynamic data,
    required bool isMultipart,
    List<File>? files,
    Map<String, File>? namedFiles,
    required String fileFieldName,
  }) async {
    if (!isMultipart) return data;

    final map = <String, dynamic>{};

    if (data is Map<String, dynamic>) {
      map.addAll(data);
    }

    for (final entry in map.entries.toList()) {
      final value = entry.value;
      if (value is File) {
        map[entry.key] = await MultipartFile.fromFile(
          value.path,
          filename: value.path.split(RegExp(r'[\\/]')).last,
        );
      } else if (value is List<File>) {
        map[entry.key] = await Future.wait(
          value.map(
            (file) => MultipartFile.fromFile(
              file.path,
              filename: file.path.split(RegExp(r'[\\/]')).last,
            ),
          ),
        );
      }
    }

    if (files != null && files.isNotEmpty) {
      if (files.length == 1) {
        map[fileFieldName] = await MultipartFile.fromFile(
          files.first.path,
          filename: files.first.path.split(RegExp(r'[\\/]')).last,
        );
      } else {
        map[fileFieldName] = await Future.wait(
          files.map(
            (file) => MultipartFile.fromFile(
              file.path,
              filename: file.path.split(RegExp(r'[\\/]')).last,
            ),
          ),
        );
      }
    }

    if (namedFiles != null && namedFiles.isNotEmpty) {
      for (final entry in namedFiles.entries) {
        map[entry.key] = await MultipartFile.fromFile(
          entry.value.path,
          filename: entry.value.path.split(RegExp(r'[\\/]')).last,
        );
      }
    }

    return FormData.fromMap(map);
  }

  void _debugLog(String? label, String message) {
    final name = label == null || label.trim().isEmpty ? 'DioClient' : label;
    _printLong('[$name]\n$message');
  }

  String _bodyToDebugString(dynamic body) {
    if (body is! FormData) return _valueToDebugString(body);

    final fields =
        body.fields.map((entry) => '${entry.key}: ${entry.value}').toList();
    final files =
        body.files
            .map(
              (entry) =>
                  '${entry.key}: {fileName: ${entry.value.filename}, length: ${entry.value.length}, contentType: ${entry.value.contentType}}',
            )
            .toList();

    return '{fields: $fields, files: $files}';
  }

  String _valueToDebugString(dynamic value) {
    if (value is FormData) return _bodyToDebugString(value);
    if (value is MultipartFile) {
      return 'MultipartFile(filename: ${value.filename}, length: ${value.length}, contentType: ${value.contentType})';
    }
    if (value is File) {
      final fileName = value.path.split(RegExp(r'[\\/]')).last;
      final size = value.existsSync() ? value.lengthSync() : 0;
      return 'File(fileName: $fileName, path: ${value.path}, sizeBytes: $size)';
    }
    if (value is Map || value is List) {
      try {
        return const JsonEncoder.withIndent(
          '  ',
        ).convert(_jsonSafeValue(value));
      } catch (_) {
        return value.toString();
      }
    }
    return value.toString();
  }

  dynamic _jsonSafeValue(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, mapValue) => MapEntry(key.toString(), _jsonSafeValue(mapValue)),
      );
    }
    if (value is List) {
      return value.map(_jsonSafeValue).toList();
    }
    if (value is MultipartFile) {
      return {
        'type': 'MultipartFile',
        'filename': value.filename,
        'length': value.length,
        'contentType': value.contentType.toString(),
      };
    }
    if (value is File) {
      final fileName = value.path.split(RegExp(r'[\\/]')).last;
      final size = value.existsSync() ? value.lengthSync() : 0;
      return {
        'type': 'File',
        'fileName': fileName,
        'path': value.path,
        'sizeBytes': size,
      };
    }
    if (value == null || value is num || value is bool || value is String) {
      return value;
    }
    return value.toString();
  }

  void _printLong(String message) {
    const chunkSize = 800;
    if (message.length <= chunkSize) {
      // ignore: avoid_print
      print(message);
      return;
    }

    for (var i = 0; i < message.length; i += chunkSize) {
      final end =
          i + chunkSize < message.length ? i + chunkSize : message.length;
      // ignore: avoid_print
      print(message.substring(i, end));
    }
  }
}
