import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor that automatically retries failed requests with exponential backoff.
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;

  RetryInterceptor({required this.dio, this.maxRetries = 3});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Only retry on connection-related errors, not on bad responses
    if (_shouldRetry(err)) {
      final extra = err.requestOptions.extra;
      final retryCount = (extra['retryCount'] as int?) ?? 0;

      if (retryCount < maxRetries) {
        final nextRetry = retryCount + 1;
        final delay = Duration(
          milliseconds: (pow(2, retryCount) * 500).toInt(),
        );

        debugPrint(
          '🔄 RetryInterceptor: Retry $nextRetry/$maxRetries '
          'after ${delay.inMilliseconds}ms for ${err.requestOptions.path}',
        );

        await Future.delayed(delay);

        err.requestOptions.extra['retryCount'] = nextRetry;

        try {
          final response = await dio.fetch(err.requestOptions);
          handler.resolve(response);
          return;
        } on DioException catch (retryErr) {
          handler.reject(retryErr);
          return;
        }
      }
    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError;
  }
}
