import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_management_app/models/user.dart';
import 'package:user_management_app/repositories/user_repository_impl.dart';

/// Fake Dio adapter for testing without real HTTP calls.
class _FakeDioAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  ResponseBody? responseBody;
  int statusCode = 200;
  DioException? error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    if (error != null) throw error!;
    return responseBody ??
        ResponseBody.fromString(
          '[]',
          statusCode,
          headers: {
            'content-type': ['application/json'],
          },
        );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late _FakeDioAdapter adapter;
  late UserRepositoryImpl repository;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'));
    adapter = _FakeDioAdapter();
    dio.httpClientAdapter = adapter;
    repository = UserRepositoryImpl(dio);
  });

  group('UserRepositoryImpl', () {
    test('getUsers returns list of users', () async {
      adapter.responseBody = ResponseBody.fromString(
        '[{"id":1,"name":"John","username":"john","email":"j@e.com","phone":"123","website":"j.com"}]',
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );

      final users = await repository.getUsers();
      expect(users.length, 1);
      expect(users.first.name, 'John');
    });

    test('getUsers throws ApiException on network error', () async {
      adapter.error = DioException(
        type: DioExceptionType.connectionTimeout,
        requestOptions: RequestOptions(path: '/users'),
      );

      expect(() => repository.getUsers(), throwsA(isA<ApiException>()));
    });

    test('getUserById returns single user', () async {
      adapter.responseBody = ResponseBody.fromString(
        '{"id":1,"name":"John","username":"john","email":"j@e.com","phone":"123","website":"j.com"}',
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );

      final user = await repository.getUserById(1);
      expect(user.id, 1);
      expect(user.name, 'John');
    });

    test('createUser sends POST and returns user', () async {
      adapter.responseBody = ResponseBody.fromString(
        '{"id":11,"name":"New","username":"new","email":"n@e.com","phone":"999","website":"n.com"}',
        201,
        headers: {
          'content-type': ['application/json'],
        },
      );

      const newUser = User(
        name: 'New',
        username: 'new',
        email: 'n@e.com',
        phone: '999',
        website: 'n.com',
      );

      final created = await repository.createUser(newUser);
      expect(created.id, 11);
      expect(created.name, 'New');
    });

    test('updateUser sends PUT and returns updated user', () async {
      adapter.responseBody = ResponseBody.fromString(
        '{"id":1,"name":"Updated","username":"up","email":"u@e.com","phone":"111","website":"u.com"}',
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );

      const user = User(
        id: 1,
        name: 'Updated',
        username: 'up',
        email: 'u@e.com',
        phone: '111',
        website: 'u.com',
      );

      final updated = await repository.updateUser(user);
      expect(updated.name, 'Updated');
    });

    test('deleteUser returns true on success', () async {
      adapter.responseBody = ResponseBody.fromString(
        '{}',
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );

      final result = await repository.deleteUser(1);
      expect(result, true);
    });

    test('bad response throws ApiException with status code', () async {
      adapter.error = DioException(
        type: DioExceptionType.badResponse,
        requestOptions: RequestOptions(path: '/users'),
        response: Response(
          requestOptions: RequestOptions(path: '/users'),
          statusCode: 404,
        ),
      );

      expect(
        () => repository.getUsers(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });
  });
}
