import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eventsapp/data/cart_store.dart';
import 'package:eventsapp/pages/cart_page.dart';

void main() {
  testWidgets('empty cart shows its empty state', (tester) async {
    cartStore.clear();

    await tester.pumpWidget(const MaterialApp(home: CartPage()));

    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
