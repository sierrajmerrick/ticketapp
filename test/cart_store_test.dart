import 'package:flutter_test/flutter_test.dart';

import 'package:eventsapp/data/cart_store.dart';
import 'package:eventsapp/data/sample_shows.dart';

void main() {
  test('cart combines quantities and calculates the total', () {
    final cart = CartStore();

    cart.add(sampleShows[0]);
    cart.add(sampleShows[0]);
    cart.add(sampleShows[1]);

    expect(cart.itemCount, 3);
    expect(cart.items, hasLength(2));
    expect(cart.items.first.quantity, 2);
    expect(cart.total, 80);

    cart.setQuantity(sampleShows[0], 1);
    cart.remove(sampleShows[1]);

    expect(cart.itemCount, 1);
    expect(cart.total, 25);
  });

  test('cart does not exceed the checkout quantity limit', () {
    final cart = CartStore();

    for (var index = 0; index < CartStore.maxQuantity; index++) {
      expect(cart.add(sampleShows.first), isTrue);
    }

    expect(cart.add(sampleShows.first), isFalse);
    expect(cart.items.single.quantity, CartStore.maxQuantity);
  });
}
