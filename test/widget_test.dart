import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventsapp/models/show.dart';
import 'package:eventsapp/pages/home_page.dart';
import 'package:eventsapp/services/show_service.dart';
import 'package:eventsapp/widgets/calendar.dart';
import 'package:eventsapp/widgets/search_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  const document = {
    'title': 'Magic Night',
    'date': '2026-12-18',
    'price': 25,
    'city': 'Missoula',
    'postalCode': '59801',
    'venue': 'Adams Center',
    'artist': 'The Magic Brothers',
  };

  test('reads Firestore dates and keeps document IDs stable', () {
    final show = ShowService.decodeShow('1', document);
    final date = DateTime.utc(2026, 12, 18);

    expect(show.id, '1');
    expect(show.date, date);
    expect(show.price, 25.0);
    expect(
      ShowService.decodeShow('another-show', {
        ...document,
        'date': Timestamp.fromDate(date),
      }).date,
      date,
    );
    expect(
      () => ShowService.decodeShow('bad-date', {
        ...document,
        'date': '2026-02-31',
      }),
      throwsFormatException,
    );
  });

  test('combines text, location and calendar date', () {
    final show = ShowService.decodeShow('1', document);

    expect(show.matchesSearch(query: ' NIGHT ', location: 'miss'), isTrue);
    expect(show.matchesSearch(query: 'brothers', location: ''), isTrue);
    expect(
      show.matchesSearch(
        query: 'aDaMs',
        location: '59801',
        onDate: DateTime(2026, 12, 18),
      ),
      isTrue,
    );
    expect(
      show.matchesSearch(
        query: 'adams',
        location: '59801',
        onDate: DateTime(2026, 12, 19),
      ),
      isFalse,
    );
    expect(show.matchesSearch(query: 'adams', location: 'Bozeman'), isFalse);
    expect(show.matchesSearch(query: 'comedy', location: 'Missoula'), isFalse);
  });

  testWidgets('search submits by keyboard and clears all filters', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final searches = <(String, DateTime?, String)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DaisySearchBar(
            firstDay: DateTime(2024),
            lastDay: DateTime(2040),
            onSearch: (location, date, query) =>
                searches.add((location, date, query)),
          ),
        ),
      ),
    );

    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'Missoula');
    await tester.enterText(fields.last, 'Magic');
    await tester.tap(find.text('All Dates'));
    await tester.pumpAndSettle();
    final day = DateTime.now().day == 15 ? 16 : 15;
    await tester.tap(find.text('$day'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.showKeyboard(fields.last);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    final now = DateTime.now();
    expect(searches.single, (
      'Missoula',
      DateTime(now.year, now.month, day),
      'Magic',
    ));

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(searches.last, ('', null, ''));
    expect(find.text('All Dates'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar markers and selected day use the supplied catalog', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final day = now.day == 15 ? 16 : 15;
    final otherDay = DateTime.utc(now.year, now.month, day);
    final show = ShowService.decodeShow('1', {
      ...document,
      'date': Timestamp.fromDate(otherDay),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EventsCalendar(
              shows: [show],
              firstDay: DateTime.utc(now.year - 1),
              lastDay: DateTime.utc(now.year + 1, 12, 31),
            ),
          ),
        ),
      ),
    );

    final calendar = tester.widget<TableCalendar<Show>>(
      find.byType(TableCalendar<Show>),
    );
    expect(calendar.eventLoader!(otherDay), [show]);
    expect(calendar.eventLoader!(today), isEmpty);
    expect(find.text('No events scheduled for this day.'), findsOneWidget);

    await tester.tap(find.text('$day'));
    await tester.pumpAndSettle();
    expect(find.text('Magic Night'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation buttons scroll to their sections', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cartCount = ValueNotifier(0);
    addTearDown(cartCount.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          showsStream: Stream<List<Show>>.value(const []),
          authStateChanges: Stream<User?>.value(null),
          cartListenable: cartCount,
          cartItemCount: () => cartCount.value,
        ),
      ),
    );
    await tester.pumpAndSettle();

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
      expect(
        tester.getTopLeft(find.text(heading)).dy,
        lessThan(viewportHeight),
      );
    }
  });
}
