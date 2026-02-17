import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/cached_user_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/user_repository_impl.dart';
import '../services/local_storage_service.dart';
import 'dio_provider.dart';

/// Provider for [UserRepository], wrapped with [CachedUserRepository]
/// for offline support.
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final remote = UserRepositoryImpl(dio);
  final cache = LocalStorageService();
  return CachedUserRepository(remote, cache);
});
