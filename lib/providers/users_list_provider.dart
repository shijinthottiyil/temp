import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../repositories/user_repository.dart';
import 'user_repository_provider.dart';

/// State for the users list
class UsersListState {
  final List<User> users;
  final bool isLoading;
  final String? error;

  const UsersListState({
    this.users = const [],
    this.isLoading = false,
    this.error,
  });

  UsersListState copyWith({List<User>? users, bool? isLoading, String? error}) {
    return UsersListState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier managing the list of users with CRUD operations
/// and **optimistic updates** for instant UI feedback.
class UsersListNotifier extends StateNotifier<UsersListState> {
  final UserRepository _repository;

  UsersListNotifier(this._repository) : super(const UsersListState()) {
    fetchUsers();
  }

  /// Fetch all users from the API
  Future<void> fetchUsers() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final users = await _repository.getUsers();
      state = state.copyWith(users: users, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Add a new user — optimistic: add temp user immediately, then replace
  Future<bool> addUser(User user) async {
    // Create a temporary user with a fake ID for instant UI feedback
    final tempUser = user.copyWith(id: DateTime.now().millisecondsSinceEpoch);
    final previousUsers = List<User>.from(state.users);

    // Optimistic: add immediately
    state = state.copyWith(users: [...state.users, tempUser]);

    try {
      final createdUser = await _repository.createUser(user);
      // Replace temp user with server response
      final updatedList = state.users
          .map((u) => u.id == tempUser.id ? createdUser : u)
          .toList();
      state = state.copyWith(users: updatedList);
      return true;
    } catch (e) {
      // Rollback on failure
      debugPrint('⚠️ Optimistic add failed, rolling back: $e');
      state = state.copyWith(users: previousUsers, error: e.toString());
      return false;
    }
  }

  /// Update a user — optimistic: apply change immediately, rollback on failure
  Future<bool> updateUser(User user) async {
    final previousUsers = List<User>.from(state.users);

    // Optimistic: update immediately
    final optimisticList = state.users
        .map((u) => u.id == user.id ? user : u)
        .toList();
    state = state.copyWith(users: optimisticList);

    try {
      final updatedUser = await _repository.updateUser(user);
      // Replace with server-confirmed version
      final confirmedList = state.users
          .map((u) => u.id == updatedUser.id ? updatedUser : u)
          .toList();
      state = state.copyWith(users: confirmedList);
      return true;
    } catch (e) {
      // Rollback on failure
      debugPrint('⚠️ Optimistic update failed, rolling back: $e');
      state = state.copyWith(users: previousUsers, error: e.toString());
      return false;
    }
  }

  /// Delete a user — optimistic: remove immediately, re-insert on failure
  Future<bool> deleteUser(int id) async {
    final previousUsers = List<User>.from(state.users);

    // Optimistic: remove immediately
    final optimisticList = state.users.where((u) => u.id != id).toList();
    state = state.copyWith(users: optimisticList);

    try {
      await _repository.deleteUser(id);
      return true;
    } catch (e) {
      // Rollback on failure
      debugPrint('⚠️ Optimistic delete failed, rolling back: $e');
      state = state.copyWith(users: previousUsers, error: e.toString());
      return false;
    }
  }

  /// Clear any existing error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for the users list state.
final usersListProvider =
    StateNotifierProvider<UsersListNotifier, UsersListState>((ref) {
      final repository = ref.watch(userRepositoryProvider);
      return UsersListNotifier(repository);
    });
