import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor that adds a simulated Authorization header to every request.
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Simulate adding an auth token
    options.headers['Authorization'] = 'Bearer demo-token-user-management-app';
    debugPrint('🔑 AuthInterceptor: Added auth header to ${options.path}');
    handler.next(options);
  }
}
