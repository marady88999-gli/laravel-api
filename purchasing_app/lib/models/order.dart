import 'customer.dart';
import 'product.dart';

class Order {
  final int id;
  final int customerId;
  final int productId;
  final int quantity;
  final double total;
  final Customer? customer;
  final Product? product;

  Order({
    required this.id,
    required this.customerId,
    required this.productId,
    required this.quantity,
    required this.total,
    this.customer,
    this.product,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customerId: json['customer_id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      total: double.parse(json['total'].toString()),
      customer:
          json['customer'] != null ? Customer.fromJson(json['customer']) : null,
      product:
          json['product'] != null ? Product.fromJson(json['product']) : null,
    );
  }
}