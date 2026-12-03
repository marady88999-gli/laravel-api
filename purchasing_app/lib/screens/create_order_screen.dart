import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/customer.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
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
      final results = await Future.wait<Object>([
        ApiService.getCustomers(),
        ApiService.getProducts(),
      ]);
      if (!mounted) return;
      setState(() {
        _customers = results[0] as List<Customer>;
        _products = results[1] as List<Product>;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Product? get _selectedProduct {
    for (final p in _products) {
      if (p.id == _productId) return p;
    }
    return null;
  }

  double get _total {
    final qty = int.tryParse(_quantityController.text) ?? 0;
    final product = _selectedProduct;
    if (product == null) return 0;
    return product.price * qty;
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
    // Client-side validation
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await ApiService.createOrder(
        customerId: _customerId!,
        productId: _productId!,
        quantity: int.parse(_quantityController.text),
      );
      if (!mounted) return;
      _showMessage('Order created successfully');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      // Server-side validation errors (for example: not enough stock)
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
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Customer (searchable)
                    SearchableDropdown<Customer>(
                      label: 'Customer',
                      items: _customers,
                      selectedId: _customerId,
                      getId: (c) => c.id,
                      getLabel: (c) => '${c.name} (#${c.id})',
                      getSearchText: (c) => '${c.name} ${c.id}',
                      onChanged: (v) => setState(() => _customerId = v),
                      validator: (v) =>
                          v == null ? 'Please select a customer' : null,
                    ),
                    const SizedBox(height: 16),

                    // Product (searchable)
                    SearchableDropdown<Product>(
                      label: 'Product',
                      items: _products,
                      selectedId: _productId,
                      getId: (p) => p.id,
                      getLabel: (p) => '${p.name} (stock: ${p.stock})',
                      getSearchText: (p) => '${p.name} ${p.id}',
                      onChanged: (v) => setState(() => _productId = v),
                      validator: (v) =>
                          v == null ? 'Please select a product' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final qty = int.tryParse(v ?? '');
                        if (qty == null || qty < 1) {
                          return 'Quantity must be at least 1';
                        }
                        final product = _selectedProduct;
                        if (product != null && qty > product.stock) {
                          return 'Only ${product.stock} in stock';
                        }
                        return null;
                      },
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
            ),
    );
  }
}

/// Dropdown ដែលអាចវាយអក្សរ/លេខ ដើម្បី filter បញ្ជី
class SearchableDropdown<T extends Object> extends StatelessWidget {
  final String label;
  final List<T> items;
  final int? selectedId;
  final int Function(T) getId;
  final String Function(T) getLabel;
  final String Function(T) getSearchText; // អ្វីដែលអាចវាយរកបាន
  final ValueChanged<int?> onChanged;
  final String? Function(int?)? validator;

  const SearchableDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.selectedId,
    required this.getId,
    required this.getLabel,
    required this.getSearchText,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    T? selected;
    for (final i in items) {
      if (getId(i) == selectedId) selected = i;
    }

    return FormField<int>(
      initialValue: selectedId,
      validator: validator,
      builder: (state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Autocomplete<T>(
              initialValue: TextEditingValue(
                text: selected != null ? getLabel(selected) : '',
              ),
              displayStringForOption: getLabel,
              optionsBuilder: (TextEditingValue value) {
                final q = value.text.toLowerCase().trim();
                if (q.isEmpty) return items;
                return items.where(
                  (i) => getSearchText(i).toLowerCase().contains(q),
                );
              },
              onSelected: (item) {
                state.didChange(getId(item));
                onChanged(getId(item));
              },
              fieldViewBuilder:
                  (context, controller, focusNode, onFieldSubmitted) {
                    return ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, _) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            labelText: label,
                            border: const OutlineInputBorder(),
                            errorText: state.errorText,
                            suffixIcon: value.text.isEmpty
                                ? const Icon(Icons.arrow_drop_down)
                                : IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      controller.clear();
                                      state.didChange(null);
                                      onChanged(null);
                                    },
                                  ),
                          ),
                          onChanged: (text) {
                            // បើអ្នកប្រើកែអក្សរ ក្រោយពីបានជ្រើសរើស ត្រូវ reset
                            if (state.value != null) {
                              state.didChange(null);
                              onChanged(null);
                            }
                          },
                        );
                      },
                    );
                  },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: 250,
                        maxWidth: constraints.maxWidth,
                      ),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final option = options.elementAt(index);
                          return ListTile(
                            dense: true,
                            title: Text(getLabel(option)),
                            onTap: () => onSelected(option),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
