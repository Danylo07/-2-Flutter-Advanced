import 'package:flutter_advanced_mc2/task4_tests/cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cart', () {
    late Cart cart;

    setUp(() => cart = Cart());

    test('порожній кошик має count == 0', () {
      expect(cart.count, 0);
    });

    test('add без qty додає одну одиницю', () {
      cart.add('apple');
      expect(cart.count, 1);
    });

    test('повторний add того ж id сумує кількість', () {
      cart.add('apple', 2);
      cart.add('apple', 3);
      expect(cart.count, 5);
    });

    test('count рахує різні товари разом', () {
      cart.add('apple', 2);
      cart.add('pear', 4);
      expect(cart.count, 6);
    });

    test('remove видаляє товар повністю', () {
      cart.add('apple', 2);
      cart.add('pear');
      cart.remove('apple');
      expect(cart.count, 1);
    });

    test('remove неіснуючого id нічого не ламає', () {
      cart.add('apple');
      expect(() => cart.remove('unknown'), returnsNormally);
      expect(cart.count, 1);
    });

    test('add з qty <= 0 кидає ArgumentError', () {
      expect(() => cart.add('apple', 0), throwsArgumentError);
      expect(() => cart.add('apple', -3), throwsArgumentError);
      expect(cart.count, 0);
    });
  });
}
