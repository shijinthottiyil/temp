import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/user.dart';

/// In-memory cache for API responses, providing offline support.
class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._();
  factory LocalStorageService() => _instance;
  LocalStorageService._();

  final Map<String, String> _cache = {};

  /// Cache the full users list
  void cacheUsers(List<User> users) {
    try {
      final jsonList = users.map((u) => u.toJson()).toList();
      _cache['users'] = jsonEncode(jsonList);
      debugPrint('💾 Cache: Stored ${users.length} users');
    } catch (e) {
      debugPrint('💾 Cache error (cacheUsers): $e');
    }
  }

  /// Retrieve cached users list, or null if not cached
  List<User>? getCachedUsers() {
    try {
      final data = _cache['users'];
      if (data == null) return null;
      final List<dynamic> jsonList = jsonDecode(data);
      final users = jsonList.map((j) => User.fromJson(j)).toList();
      debugPrint('💾 Cache: Retrieved ${users.length} cached users');
      return users;
    } catch (e) {
      debugPrint('💾 Cache error (getCachedUsers): $e');
      return null;
    }
  }

  /// Cache a single user
  void cacheUser(User user) {
    try {
      _cache['user_${user.id}'] = jsonEncode(user.toJson());
    } catch (e) {
      debugPrint('💾 Cache error (cacheUser): $e');
    }
  }

  /// Retrieve a cached user by ID, or null
  User? getCachedUser(int id) {
    try {
      final data = _cache['user_$id'];
      if (data == null) return null;
      return User.fromJson(jsonDecode(data));
    } catch (e) {
      debugPrint('💾 Cache error (getCachedUser): $e');
      return null;
    }
  }

  /// Remove a cached user
  void removeCachedUser(int id) {
    _cache.remove('user_$id');
  }

  /// Clear all cached data
  void clearCache() {
    _cache.clear();
    debugPrint('💾 Cache: Cleared');
  }
}
