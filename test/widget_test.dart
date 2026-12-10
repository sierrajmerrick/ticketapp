import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eventsapp/data/cart_store.dart';
import 'package:eventsapp/pages/cart_page.dart';
import 'package:eventsapp/pages/home_page.dart';

void main() {
  testWidgets('empty cart shows its empty state', (tester) async {
    cartStore.clear();

    await tester.pumpWidget(const MaterialApp(home: CartPage()));

    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('navigation buttons scroll to their sections', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    final viewportHeight = tester.getSize(find.byType(Scaffold)).height;
    for (final section in [
      'Upcoming Shows',
      'Deals',
      'Showtimes',
      'Policies',
    ]) {
      await tester.tap(find.widgetWithText(TextButton, section));
      await tester.pumpAndSettle();

      final heading = section == 'Upcoming Shows'
          ? 'UPCOMING SHOWS'
          : section.toUpperCase();
      expect(tester.getTopLeft(find.text(heading)).dy, lessThan(viewportHeight));
    }
  });
}
