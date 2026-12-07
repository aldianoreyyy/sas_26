import 'package:flutter_test/flutter_test.dart';

import 'package:camp/models/user_model.dart';

void main() {
  test('treats hosted database user role as a customer', () {
    final user = User.fromJson({
      'id': 1,
      'nama': 'Test User',
      'email': 'test@example.com',
      'role': 'user',
    });

    expect(user.isCustomer, isTrue);
    expect(user.isAdmin, isFalse);
  });

  test('keeps customer role compatible with the local database schema', () {
    final user = User.fromJson({
      'id': 1,
      'nama': 'Test User',
      'email': 'test@example.com',
      'role': 'customer',
    });

    expect(user.isCustomer, isTrue);
  });
}
