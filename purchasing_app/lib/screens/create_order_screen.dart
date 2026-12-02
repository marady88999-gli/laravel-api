import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  List<Customer> _customers = [];
  List<Product> _products = [];
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;

  int? _customerId;
  int? _productId;
  final _quantityController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        ApiService.getCustomers(),
        ApiService.getProducts(),
      ]);
      setState(() {
        _customers = results[0] as List<Customer>;
        _products = results[1] as List<Product>;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loadError = e.toString();
        _loading = false;
      });
    }
  }

  double get _total {
    final qty = int.tryParse(_quantityController.text) ?? 0;
    final product = _products.where((p) => p.id == _productId);
    if (product.isEmpty) return 0;
    return product.first.price * qty;
  }

  void _showMessage(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _submit() async {
    final qty = int.tryParse(_quantityController.text);
    if (_customerId == null || _productId == null || qty == null || qty < 1) {
      _showMessage('Please select a customer, a product and a valid quantity',
          error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      await ApiService.createOrder(
        customerId: _customerId!,
        productId: _productId!,
        quantity: qty,
      );
      if (!mounted) return;
      _showMessage('Order created successfully');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''), error: true);
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Order')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(child: Text('Error: $_loadError'))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView(
                    children: [
                      DropdownButtonFormField<int>(
                        value: _customerId,
                        decoration: const InputDecoration(
                          labelText: 'Customer',
                          border: OutlineInputBorder(),
                        ),
                        items: _customers
                            .map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _customerId = v),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _productId,
                        decoration: const InputDecoration(
                          labelText: 'Product',
                          border: OutlineInputBorder(),
                        ),
                        items: _products
                            .map((p) => DropdownMenuItem(
                                  value: p.id,
                                  child: Text(
                                    '${p.name} (stock: ${p.stock})',
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _productId = v),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Total: \$${_total.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _submitting ? null : _submit,
                        child: _submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Create Order'),
                      ),
                    ],
                  ),
                ),
    );
  }
}