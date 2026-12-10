import 'dart:convert';

import 'package:http/http.dart' as http;

import '../i18n/locale.dart';
import 'models.dart';

/// A failed call to the gateway. [statusCode] is the HTTP status, or 503 when
/// the gateway could not be reached or sent an unreadable answer.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Calls the gateway on behalf of one browser request.
///
/// The site keeps no session of its own: it forwards the browser's `Cookie`
/// and `Accept-Language` headers, and the gateway decides who the user is.
class GatewayClient {
  GatewayClient({required this.baseUrl, required http.Client httpClient, this.forwardHeaders = const {}})
    : _http = httpClient;

  /// The headers of a browser request that are passed on to the gateway.
  static const forwardedHeaderNames = ['cookie', 'accept-language'];

  final Uri baseUrl;
  final http.Client _http;

  /// Headers of the browser request passed on with every call.
  final Map<String, String> forwardHeaders;

  Future<HomePage> homePage(AppLocale locale) => _get('/api/pages/home', {'lang': locale.name}).then(HomePage.fromJson);

  Future<List<ProductSummary>> products(AppLocale locale) => _get(
    '/api/products',
    {'lang': locale.name},
  ).then((json) => (json['items'] as List<Object?>).map((e) => ProductSummary.fromJson(e as Json)).toList());

  Future<Product> product(String slug, AppLocale locale) =>
      _get('/api/products/${Uri.encodeComponent(slug)}', {'lang': locale.name}).then(Product.fromJson);

  Future<List<PostSummary>> posts(AppLocale locale) => _get(
    '/api/posts',
    {'lang': locale.name},
  ).then((json) => (json['items'] as List<Object?>).map((e) => PostSummary.fromJson(e as Json)).toList());

  Future<Post> post(String slug, AppLocale locale) =>
      _get('/api/posts/${Uri.encodeComponent(slug)}', {'lang': locale.name}).then(Post.fromJson);

  Future<User> me() => _get('/api/me').then(User.fromJson);

  Future<Cart> cart(AppLocale locale) => _get('/api/cart', {'lang': locale.name}).then(Cart.fromJson);

  Future<List<Order>> orders() =>
      _get('/api/orders')
          .then((json) => (json['items'] as List<Object?>).map((e) => Order.fromJson(e as Json)).toList());

  Future<Order> order(String id) => _get('/api/orders/${Uri.encodeComponent(id)}').then(Order.fromJson);

  Future<Json> _get(String path, [Map<String, String>? query]) async {
    final uri = baseUrl.replace(path: path, queryParameters: query);
    final http.Response response;
    try {
      response = await _http.get(uri, headers: {...forwardHeaders, 'accept': 'application/json'});
    } on Exception catch (e) {
      throw ApiException(503, 'gateway unreachable: $e');
    }
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, _errorMessage(response));
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes)) as Json;
    } on Object catch (e) {
      throw ApiException(503, 'unreadable gateway answer from $path: $e');
    }
  }

  static String _errorMessage(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map && body['error'] is String) return body['error'] as String;
    } on FormatException {
      // fall through
    }
    return 'HTTP ${response.statusCode}';
  }
}
