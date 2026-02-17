import '../models/user.dart';

/// Abstract repository defining user data operations.
abstract class UserRepository {
  /// Fetch all users
  Future<List<User>> getUsers();

  /// Fetch a single user by [id]
  Future<User> getUserById(int id);

  /// Create a new user
  Future<User> createUser(User user);

  /// Update an existing user
  Future<User> updateUser(User user);

  /// Delete a user by [id]
  Future<bool> deleteUser(int id);
}
