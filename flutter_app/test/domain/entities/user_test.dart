import 'package:flutter_test/flutter_test.dart';
import 'package:flowplan_app/domain/entities/user.dart';

void main() {
  group('User Entity Tests', () {
    test('should create User with all properties', () {
      // Arrange
      const user = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
        orgName: 'Test Org',
        avatarUrl: 'https://example.com/avatar.jpg',
      );

      // Assert
      expect(user.id, equals(1));
      expect(user.username, equals('testuser'));
      expect(user.email, equals('test@example.com'));
      expect(user.role, equals('USER'));
      expect(user.orgName, equals('Test Org'));
      expect(user.avatarUrl, equals('https://example.com/avatar.jpg'));
    });

    test('should create User with required properties only', () {
      // Arrange
      const user = User(
        id: 2,
        username: 'anotheruser',
        email: 'another@example.com',
        role: 'ADMIN',
      );

      // Assert
      expect(user.id, equals(2));
      expect(user.username, equals('anotheruser'));
      expect(user.email, equals('another@example.com'));
      expect(user.role, equals('ADMIN'));
      expect(user.orgName, isNull);
      expect(user.avatarUrl, isNull);
    });

    test('should support equality comparison', () {
      // Arrange
      const user1 = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      const user2 = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      const user3 = User(
        id: 2,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      // Assert
      expect(user1, equals(user2));
      expect(user1, isNot(equals(user3)));
    });

    test('should copy with new values', () {
      // Arrange
      const originalUser = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      // Act
      final copiedUser = originalUser.copyWith(
        username: 'newusername',
        role: 'ADMIN',
      );

      // Assert
      expect(copiedUser.id, equals(originalUser.id));
      expect(copiedUser.username, equals('newusername'));
      expect(copiedUser.email, equals(originalUser.email));
      expect(copiedUser.role, equals('ADMIN'));
      expect(copiedUser.orgName, equals(originalUser.orgName));
      expect(copiedUser.avatarUrl, equals(originalUser.avatarUrl));
    });

    test('should copy with same values when no changes', () {
      // Arrange
      const originalUser = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
        orgName: 'Test Org',
      );

      // Act
      final copiedUser = originalUser.copyWith();

      // Assert
      expect(copiedUser, equals(originalUser));
    });

    test('should have proper string representation in toString', () {
      // Arrange
      const user = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      // Act
      final stringRepresentation = user.toString();

      // Assert
      expect(stringRepresentation, contains('User'));
      expect(stringRepresentation, contains('1'));
      expect(stringRepresentation, contains('testuser'));
    });

    test('should handle hashCode correctly', () {
      // Arrange
      const user1 = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      const user2 = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      const user3 = User(
        id: 2,
        username: 'testuser',
        email: 'test@example.com',
        role: 'USER',
      );

      // Assert
      expect(user1.hashCode, equals(user2.hashCode));
      expect(user1.hashCode, isNot(equals(user3.hashCode)));
    });
  });
}