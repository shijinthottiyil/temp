import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import 'users_list_provider.dart';

/// Provider for the current search query.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Provider that returns users filtered by the search query (name or email).
final filteredUsersProvider = Provider<List<User>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final usersState = ref.watch(usersListProvider);

  if (query.isEmpty) return usersState.users;

  return usersState.users.where((user) {
    return user.name.toLowerCase().contains(query) ||
        user.email.toLowerCase().contains(query) ||
        user.username.toLowerCase().contains(query);
  }).toList();
});
