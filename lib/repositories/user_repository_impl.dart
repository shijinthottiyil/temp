import 'package:dio/dio.dart';

import '../models/user.dart';
import '../utils/constants.dart';
import 'user_repository.dart';

/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

/// Concrete implementation of [UserRepository] using Dio HTTP client.
class UserRepositoryImpl implements UserRepository {
  final Dio _dio;

  UserRepositoryImpl(this._dio);

  @override
  Future<List<User>> getUsers() async {
    try {
      final response = await _dio.get(AppConstants.usersEndpoint);
      final List<dynamic> data = response.data;
      return data.map((json) => User.fromJson(json)).toList();
    } on DioException catch (e) {
      throw ApiException(
        _getDioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ApiException('Failed to fetch users: $e');
    }
  }

  @override
  Future<User> getUserById(int id) async {
    try {
      final response = await _dio.get(AppConstants.userByIdEndpoint(id));
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(
        _getDioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ApiException('Failed to fetch user: $e');
    }
  }

  @override
  Future<User> createUser(User user) async {
    try {
      final response = await _dio.post(
        AppConstants.usersEndpoint,
        data: user.toJson(),
      );
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(
        _getDioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ApiException('Failed to create user: $e');
    }
  }

  @override
  Future<User> updateUser(User user) async {
    try {
      final response = await _dio.put(
        AppConstants.userByIdEndpoint(user.id!),
        data: user.toJson(),
      );
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(
        _getDioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ApiException('Failed to update user: $e');
    }
  }

  @override
  Future<bool> deleteUser(int id) async {
    try {
      await _dio.delete(AppConstants.userByIdEndpoint(id));
      return true;
    } on DioException catch (e) {
      throw ApiException(
        _getDioErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ApiException('Failed to delete user: $e');
    }
  }

  /// Maps [DioException] types to user-friendly error messages.
  String _getDioErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.badResponse:
        return _getStatusCodeMessage(e.response?.statusCode);
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Maps HTTP status codes to user-friendly messages.
  String _getStatusCodeMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized. Please log in again.';
      case 403:
        return 'Forbidden. You do not have permission.';
      case 404:
        return 'Resource not found.';
      case 500:
        return 'Internal server error. Please try again later.';
      default:
        return 'Server error (status: $statusCode).';
    }
  }
}
