import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/cart_store.dart';

class StripeCheckoutService {
  static final Uri _endpoint = Uri.parse(
    'https://us-central1-eventsappfinalproj.cloudfunctions.net/createCheckoutSession',
  );

  static Future<Uri> createSession(List<CartItem> items) async {
    final response = await http.post(
      _endpoint,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'items': items.map((item) {
          final showId = int.tryParse(item.show.id);
          if (showId == null) {
            throw const FormatException(
              'This show is unavailable in the legacy checkout catalog.',
            );
          }
          return {'showId': showId, 'quantity': item.quantity};
        }).toList(),
      }),
    );

    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const FormatException(
        'Stripe checkout returned an invalid response.',
      );
    } on TypeError {
      throw const FormatException(
        'Stripe checkout returned an invalid response.',
      );
    }

    if (response.statusCode != 200) {
      final message = body['error'];
      throw Exception(
        message is String ? message : 'Unable to create Stripe checkout.',
      );
    }

    final checkoutUrl = body['url'];
    if (checkoutUrl is! String) {
      throw const FormatException('Stripe checkout URL was missing.');
    }

    final uri = Uri.tryParse(checkoutUrl);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'checkout.stripe.com') {
      throw const FormatException('Stripe checkout returned an invalid URL.');
    }

    return uri;
  }
}
