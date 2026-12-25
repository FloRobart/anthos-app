import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/interceptors/auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [Dio] instance shared by the API clients, with its interceptors.
final dioProvider = Provider<Dio>((ref) {
  /* Without limits, a server that does not answer would keep a spinner forever. The music files
     take longer: their requests set their own limits */
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(authManager: ref.read(authNotifierProvider.notifier)),
  );

  /* Debug builds only: in a release, these logs would show the JWT and the login codes in the
     console. The bodies are not logged: a page of the library holds thousands of tracks */
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false),
    );
  }

  return dio;
});

/// Provides the [ApiClient].
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(dio: ref.read(dioProvider));
});

/// The HTTP methods the application uses.
enum HttpMethod { get, post, put, delete }

/// HTTP client shared by every API client of the application.
class ApiClient {
  const ApiClient({required this.dio});

  final Dio dio;

  /// Sends a request. The JWT is added by [AuthInterceptor], unless [authenticated] is false.
  /// Throws a [DioException] if the request fails or if the server answers with an error.
  Future<Response<dynamic>> request(
    HttpMethod method,
    String url, {
    bool authenticated = true,
    Object? body,
    Map<String, dynamic>? queryParameters,
  }) {
    return dio.request<dynamic>(
      url,
      data: body,
      queryParameters: queryParameters,
      options: Options(
        method: method.name.toUpperCase(),
        extra: {'authenticated': authenticated},
      ),
    );
  }
}

/// Reads a JSON object in the answer of an API.
/// Throws a [FormatException] if the answer is not a JSON object.
Map<String, dynamic> readJsonObject(dynamic responseData) {
  if (responseData is Map) return Map<String, dynamic>.from(responseData);

  throw FormatException('Unexpected JSON object: ${responseData.runtimeType}');
}
