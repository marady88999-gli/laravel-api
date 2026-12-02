import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/customer.dart';
import '../models/order.dart';
import '../models/product.dart';

class ApiService {
  // Windows / Chrome:      http://127.0.0.1:8000/api
  // Android Emulator:      http://10.0.2.2:8000/api
  // Real phone:            http://YOUR_PC_IP:8000/api
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Works for both a plain array and a paginated response ({"data": [...]})
  static List<dynamic> _extractList(String body) {
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'];
    }
    return decoded as List<dynamic>;
  }

  static Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/products'), headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load products (${res.statusCode})');
    }
    return _extractList(res.body).map((e) => Product.fromJson(e)).toList();
  }

  static Future<List<Customer>> getCustomers() async {
    final res = await http.get(Uri.parse('$baseUrl/customers'), headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load customers (${res.statusCode})');
    }
    return _extractList(res.body).map((e) => Customer.fromJson(e)).toList();
  }

  static Future<List<Order>> getOrders() async {
    final res = await http.get(Uri.parse('$baseUrl/orders'), headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load orders (${res.statusCode})');
    }
    return _extractList(res.body).map((e) => Order.fromJson(e)).toList();
  }

  static Future<Order> createOrder({
    required int customerId,
    required int productId,
    required int quantity,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: _headers,
      body: jsonEncode({
        'customer_id': customerId,
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    if (res.statusCode == 201) {
      return Order.fromJson(jsonDecode(res.body));
    }

    // 422: "Not enough stock" or validation errors
    String message = 'Failed to create order (${res.statusCode})';
    try {
      final body = jsonDecode(res.body);
      if (body['message'] != null) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }
}