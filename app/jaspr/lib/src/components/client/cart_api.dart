import 'dart:convert';

import 'package:http/http.dart' as http;

/// Cart calls made from the browser by the islands. The browser sends the
/// cart cookie itself, because the API is on the site's own origin.
abstract final class CartApi {
  static Uri _url(String path) => Uri.base.resolve(path);

  /// Number of items in the cart, or null if the gateway did not answer.
  static Future<int?> count() async {
    try {
      final response = await http.get(_url('/api/cart'), headers: {'accept': 'application/json'});
      return response.statusCode == 200 ? _count(response.body) : null;
    } on Exception {
      return null;
    }
  }

  /// Adds one product; returns the new number of items, or null on failure.
  static Future<int?> add(String productId, String lang) async {
    try {
      final response = await http.post(
        _url('/api/cart/items?lang=$lang'),
        headers: {'content-type': 'application/json', 'accept': 'application/json'},
        body: jsonEncode({'product_id': productId, 'quantity': 1}),
      );
      return response.statusCode == 200 ? _count(response.body) : null;
    } on Exception {
      return null;
    }
  }

  static int? _count(String body) {
    final json = jsonDecode(body);
    return json is Map && json['count'] is int ? json['count'] as int : null;
  }
}
