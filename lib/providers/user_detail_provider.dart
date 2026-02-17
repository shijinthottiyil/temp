import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import 'user_repository_provider.dart';

/// Provider family for fetching a single user by ID.
/// AutoDispose ensures the provider is disposed when no longer listened to.
final userDetailProvider = FutureProvider.autoDispose.family<User, int>((
  ref,
  id,
) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUserById(id);
});
