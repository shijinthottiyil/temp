import 'package:flutter_test/flutter_test.dart';
import 'package:user_management_app/models/user.dart';
import 'package:user_management_app/providers/users_list_provider.dart';
import 'package:user_management_app/repositories/user_repository.dart';

/// A mock repository for testing the notifier in isolation.
class _MockUserRepository implements UserRepository {
  List<User> usersToReturn = [];
  User? userToReturn;
  bool shouldThrow = false;

  @override
  Future<List<User>> getUsers() async {
    if (shouldThrow) throw Exception('Network error');
    return usersToReturn;
  }

  @override
  Future<User> getUserById(int id) async {
    if (shouldThrow) throw Exception('Network error');
    return userToReturn ?? usersToReturn.firstWhere((u) => u.id == id);
  }

  @override
  Future<User> createUser(User user) async {
    if (shouldThrow) throw Exception('Create failed');
    return user.copyWith(id: 99);
  }

  @override
  Future<User> updateUser(User user) async {
    if (shouldThrow) throw Exception('Update failed');
    return user;
  }

  @override
  Future<bool> deleteUser(int id) async {
    if (shouldThrow) throw Exception('Delete failed');
    return true;
  }
}

void main() {
  late _MockUserRepository mockRepo;
  late UsersListNotifier notifier;

  const testUsers = [
    User(
      id: 1,
      name: 'Alice',
      username: 'alice',
      email: 'a@a.com',
      phone: '111',
      website: 'a.com',
    ),
    User(
      id: 2,
      name: 'Bob',
      username: 'bob',
      email: 'b@b.com',
      phone: '222',
      website: 'b.com',
    ),
  ];

  setUp(() {
    mockRepo = _MockUserRepository();
    mockRepo.usersToReturn = List.from(testUsers);
    notifier = UsersListNotifier(mockRepo);
  });

  tearDown(() {
    notifier.dispose();
  });

  group('UsersListNotifier', () {
    test('fetchUsers loads users into state', () async {
      // Constructor calls fetchUsers automatically, wait for it
      await Future.delayed(const Duration(milliseconds: 100));
      expect(notifier.state.users.length, 2);
      expect(notifier.state.isLoading, false);
      expect(notifier.state.error, isNull);
    });

    test('fetchUsers sets error on failure', () async {
      mockRepo.shouldThrow = true;
      await notifier.fetchUsers();
      expect(notifier.state.error, isNotNull);
      expect(notifier.state.isLoading, false);
    });

    test('addUser adds to state optimistically then replaces', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      const newUser = User(
        name: 'Charlie',
        username: 'charlie',
        email: 'c@c.com',
        phone: '333',
        website: 'c.com',
      );

      final result = await notifier.addUser(newUser);
      expect(result, true);
      expect(notifier.state.users.length, 3);
      // The server response gives id 99
      expect(notifier.state.users.last.id, 99);
    });

    test('addUser rolls back on failure', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      mockRepo.shouldThrow = true;

      const newUser = User(
        name: 'Fail',
        username: 'fail',
        email: 'f@f.com',
        phone: '000',
        website: 'f.com',
      );

      final result = await notifier.addUser(newUser);
      expect(result, false);
      // Reverts to original 2 users
      expect(notifier.state.users.length, 2);
      expect(notifier.state.error, isNotNull);
    });

    test('updateUser applies optimistic update', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      final updated = testUsers[0].copyWith(name: 'Alice Updated');

      final result = await notifier.updateUser(updated);
      expect(result, true);
      expect(notifier.state.users.first.name, 'Alice Updated');
    });

    test('updateUser rolls back on failure', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      mockRepo.shouldThrow = true;
      final updated = testUsers[0].copyWith(name: 'Should Revert');

      final result = await notifier.updateUser(updated);
      expect(result, false);
      expect(notifier.state.users.first.name, 'Alice');
    });

    test('deleteUser removes optimistically', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      final result = await notifier.deleteUser(1);
      expect(result, true);
      expect(notifier.state.users.length, 1);
      expect(notifier.state.users.first.id, 2);
    });

    test('deleteUser rolls back on failure', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      mockRepo.shouldThrow = true;

      final result = await notifier.deleteUser(1);
      expect(result, false);
      expect(notifier.state.users.length, 2);
    });

    test('clearError resets error to null', () async {
      mockRepo.shouldThrow = true;
      await notifier.fetchUsers();
      expect(notifier.state.error, isNotNull);

      notifier.clearError();
      expect(notifier.state.error, isNull);
    });
  });
}
