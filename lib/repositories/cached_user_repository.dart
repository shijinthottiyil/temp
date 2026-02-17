import '../models/user.dart';
import '../services/local_storage_service.dart';
import 'user_repository.dart';

/// A caching decorator around [UserRepository].
/// Tries network first; on failure, falls back to cached data.
class CachedUserRepository implements UserRepository {
  final UserRepository _remote;
  final LocalStorageService _cache;

  CachedUserRepository(this._remote, this._cache);

  @override
  Future<List<User>> getUsers() async {
    try {
      final users = await _remote.getUsers();
      _cache.cacheUsers(users);
      return users;
    } catch (e) {
      // Fallback to cache on network error
      final cached = _cache.getCachedUsers();
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
      rethrow;
    }
  }

  @override
  Future<User> getUserById(int id) async {
    try {
      final user = await _remote.getUserById(id);
      _cache.cacheUser(user);
      return user;
    } catch (e) {
      final cached = _cache.getCachedUser(id);
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }

  @override
  Future<User> createUser(User user) async {
    final created = await _remote.createUser(user);
    // Update cache with the new user
    final cachedUsers = _cache.getCachedUsers() ?? [];
    cachedUsers.add(created);
    _cache.cacheUsers(cachedUsers);
    return created;
  }

  @override
  Future<User> updateUser(User user) async {
    final updated = await _remote.updateUser(user);
    _cache.cacheUser(updated);
    // Also update the list cache
    final cachedUsers = _cache.getCachedUsers();
    if (cachedUsers != null) {
      final updatedList = cachedUsers
          .map((u) => u.id == updated.id ? updated : u)
          .toList();
      _cache.cacheUsers(updatedList);
    }
    return updated;
  }

  @override
  Future<bool> deleteUser(int id) async {
    final result = await _remote.deleteUser(id);
    _cache.removeCachedUser(id);
    // Also update the list cache
    final cachedUsers = _cache.getCachedUsers();
    if (cachedUsers != null) {
      final updatedList = cachedUsers.where((u) => u.id != id).toList();
      _cache.cacheUsers(updatedList);
    }
    return result;
  }
}
