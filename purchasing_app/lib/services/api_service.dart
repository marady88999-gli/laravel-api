import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/customer.dart';
import '../models/order.dart';
import '../models/product.dart';

class ApiService {
  // Real phone: ដាក់ IP កុំព្យូទ័ររបស់អ្នក (ឧ. 192.168.1.10) ហើយប្តូរ useRealPhone = true
  static const bool useRealPhone = false;
  static const String _pcIp = '192.168.1.10';

  // Chrome / Windows:   http://127.0.0.1:8000/api
  // Android Emulator:   http://10.0.2.2:8000/api
  // Real phone:         http://YOUR_PC_IP:8000/api
  static String get baseUrl {
    if (useRealPhone) return 'http://$_pcIp:8000/api';
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000/api';
    return 'http://127.0.0.1:8000/api';
  }

  static const Duration _timeout = Duration(seconds: 15);

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Build a URL and skip empty query values
  static Uri _uri(String path, [Map<String, String?> query = const {}]) {
    final params = <String, String>{};
    query.forEach((key, value) {
      if (value != null && value.trim().isNotEmpty) {
        params[key] = value.trim();
      }
    });
    return Uri.parse('$baseUrl$path')
        .replace(queryParameters: params.isEmpty ? null : params);
  }

  // Works for both a plain array and a paginated response ({"data": [...]})
  static List<dynamic> _extractList(String body) {
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'];
    }
    return decoded as List<dynamic>;
  }

  // Reads Laravel validation errors ({"errors": {"field": ["msg"]}}) or "message"
  static String _errorMessage(http.Response res, String fallback) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          return errors.values
              .expand((e) => e is List ? e : [e])
              .map((e) => e.toString())
              .join('\n');
        }
        if (body['message'] != null) return body['message'].toString();
      }
    } catch (_) {}
    return '$fallback (${res.statusCode})';
  }

  static Future<http.Response> _get(Uri uri) async {
    try {
      return await http.get(uri, headers: _headers).timeout(_timeout);
    } on TimeoutException {
      throw Exception('Server is not responding. Please try again.');
    }
  }

  // ---------- Products ----------
  static Future<List<Product>> getProducts({
    String? search,
    bool inStockOnly = false,
  }) async {
    final res = await _get(_uri('/products', {
      'search': search,
      'in_stock': inStockOnly ? '1' : null,
    }));
    if (res.statusCode != 200) {
      throw Exception(_errorMessage(res, 'Failed to load products'));
    }
    return _extractList(res.body).map((e) => Product.fromJson(e)).toList();
  }

  // ---------- Customers ----------
  static Future<List<Customer>> getCustomers({String? search}) async {
    final res = await _get(_uri('/customers', {'search': search}));
    if (res.statusCode != 200) {
      throw Exception(_errorMessage(res, 'Failed to load customers'));
    }
    return _extractList(res.body).map((e) => Customer.fromJson(e)).toList();
  }

  // ---------- Orders ----------
  // from / to format: yyyy-MM-dd
  static Future<List<Order>> getOrders({
    String? search,
    int? customerId,
    String? from,
    String? to,
  }) async {
    final res = await _get(_uri('/orders', {
      'search': search,
      'customer_id': customerId?.toString(),
      'from': from,
      'to': to,
    }));
    if (res.statusCode != 200) {
      throw Exception(_errorMessage(res, 'Failed to load orders'));
    }
    return _extractList(res.body).map((e) => Order.fromJson(e)).toList();
  }

  static Future<Order> createOrder({
    required int customerId,
    required int productId,
    required int quantity,
  }) async {
    try {
      final res = await http
          .post(
            _uri('/orders'),
            headers: _headers,
            body: jsonEncode({
              'customer_id': customerId,
              'product_id': productId,
              'quantity': quantity,
            }),
          )
          .timeout(_timeout);

      if (res.statusCode == 201) {
        return Order.fromJson(jsonDecode(res.body));
      }
      throw Exception(_errorMessage(res, 'Failed to create order'));
    } on TimeoutException {
      throw Exception('Server is not responding. Please try again.');
    }
  }
}