import 'package:flutter_test/flutter_test.dart';
import 'package:user_management_app/models/user.dart';

void main() {
  group('User Model', () {
    const testJson = {
      'id': 1,
      'name': 'John Doe',
      'username': 'johndoe',
      'email': 'john@example.com',
      'phone': '555-1234',
      'website': 'johndoe.com',
    };

    const testUser = User(
      id: 1,
      name: 'John Doe',
      username: 'johndoe',
      email: 'john@example.com',
      phone: '555-1234',
      website: 'johndoe.com',
    );

    test('fromJson creates User correctly', () {
      final user = User.fromJson(testJson);
      expect(user.id, 1);
      expect(user.name, 'John Doe');
      expect(user.username, 'johndoe');
      expect(user.email, 'john@example.com');
      expect(user.phone, '555-1234');
      expect(user.website, 'johndoe.com');
    });

    test('fromJson handles missing fields with defaults', () {
      final user = User.fromJson({'id': 2});
      expect(user.id, 2);
      expect(user.name, '');
      expect(user.username, '');
      expect(user.email, '');
      expect(user.phone, '');
      expect(user.website, '');
    });

    test('toJson produces correct map', () {
      final json = testUser.toJson();
      expect(json['id'], 1);
      expect(json['name'], 'John Doe');
      expect(json['username'], 'johndoe');
      expect(json['email'], 'john@example.com');
      expect(json['phone'], '555-1234');
      expect(json['website'], 'johndoe.com');
    });

    test('toJson omits id when null', () {
      const user = User(
        name: 'Test',
        username: 'test',
        email: 'test@test.com',
        phone: '123',
        website: 'test.com',
      );
      final json = user.toJson();
      expect(json.containsKey('id'), false);
    });

    test('copyWith creates new instance with updated fields', () {
      final updated = testUser.copyWith(
        name: 'Jane Doe',
        email: 'jane@example.com',
      );
      expect(updated.name, 'Jane Doe');
      expect(updated.email, 'jane@example.com');
      // Unchanged fields
      expect(updated.id, 1);
      expect(updated.username, 'johndoe');
      expect(updated.phone, '555-1234');
      expect(updated.website, 'johndoe.com');
    });

    test('copyWith preserves all fields when no args passed', () {
      final copy = testUser.copyWith();
      expect(copy, testUser);
    });

    test('equality works correctly', () {
      const user1 = User(
        id: 1,
        name: 'A',
        username: 'a',
        email: 'a@a.com',
        phone: '1',
        website: 'a.com',
      );
      const user2 = User(
        id: 1,
        name: 'A',
        username: 'a',
        email: 'a@a.com',
        phone: '1',
        website: 'a.com',
      );
      const user3 = User(
        id: 2,
        name: 'B',
        username: 'b',
        email: 'b@b.com',
        phone: '2',
        website: 'b.com',
      );

      expect(user1 == user2, true);
      expect(user1 == user3, false);
      expect(user1.hashCode == user2.hashCode, true);
    });

    test('toString returns descriptive string', () {
      final str = testUser.toString();
      expect(str, contains('John Doe'));
      expect(str, contains('johndoe'));
    });
  });
}
