import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/show.dart';

class ShowService {
  ShowService(FirebaseFirestore firestore)
    : _shows = firestore.collection('shows');

  final CollectionReference<Map<String, dynamic>> _shows;

  Stream<List<Show>> watchShows() {
    return _shows.snapshots().map((snapshot) {
      final shows = <Show>[];
      for (final document in snapshot.docs) {
        try {
          shows.add(decodeShow(document.id, document.data()));
        } on FormatException catch (error) {
          debugPrint('Invalid show ${document.id}: ${error.message}');
        }
      }
      if (shows.isEmpty && snapshot.docs.isNotEmpty) {
        throw const FormatException('No valid show documents.');
      }
      return shows..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate == 0 ? a.title.compareTo(b.title) : byDate;
      });
    });
  }

  @visibleForTesting
  static Show decodeShow(String id, Map<String, dynamic> data) {
    String readText(String field) {
      final value = data[field];
      return value is String ? value.trim() : '';
    }

    final title = readText('title');
    final price = data['price'];
    final date = _readDate(data['date']);
    if (title.isEmpty || price is! num || !price.isFinite || price < 0) {
      throw const FormatException('Expected a title and a non-negative price.');
    }

    return Show(
      id: id,
      title: title,
      description: readText('description'),
      date: date,
      time: readText('time'),
      price: price.toDouble(),
      imagePath: readText('imagePath'),
      stripeLink: readText('stripeLink'),
      city: readText('city'),
      venue: readText('venue'),
      artist: readText('artist'),
      postalCode: readText('postalCode'),
    );
  }

  static DateTime _readDate(Object? value) {
    // Date-only fields use the venue's calendar day, independent of the browser.
    if (value is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      final date = DateTime.tryParse('${value}T00:00:00Z');
      if (date != null &&
          date.year >= 1 &&
          date.toIso8601String().startsWith('${value}T')) {
        return date;
      }
    }
    if (value is Timestamp) {
      final date = value.toDate().toUtc();
      return DateTime.utc(date.year, date.month, date.day);
    }
    throw const FormatException('Expected a calendar date (YYYY-MM-DD).');
  }
}
