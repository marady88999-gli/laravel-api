import 'dart:async';

import 'package:flutter/material.dart';

import '../models/customer.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import 'create_order_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<Customer> _customers = [];
  String? _customerLoadError;
  int? _customerId;
  DateTimeRange? _range;
  late Future<List<Order>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    try {
      final customers = await ApiService.getCustomers();
      if (!mounted) return;
      setState(() {
        _customers = customers;
        _customerLoadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _customerLoadError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) => d.toIso8601String().substring(0, 10);

  bool get _filtersActive =>
      _searchController.text.isNotEmpty ||
      _customerId != null ||
      _range != null;

  Future<List<Order>> _fetch() => ApiService.getOrders(
    search: _searchController.text,
    customerId: _customerId,
    from: _range == null ? null : _fmt(_range!.start),
    to: _range == null ? null : _fmt(_range!.end),
  );

 void _reload() {
  setState(() {
    _future = _fetch();
  });
}

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _range,
    );
    if (!mounted || picked == null) return;
    _range = picked;
    _reload();
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    _customerId = null;
    _range = null;
    _reload();
  }

  Future<void> _refresh() async {
    _reload();
    await _future;
  }

  Future<void> _openCreate() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
    );
    if (created == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Create Order'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: const InputDecoration(
                    hintText: 'Search customer or product',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int?>(
                            value: _customerId,
                            isExpanded: true,
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('All customers'),
                              ),
                              ..._customers.map(
                                (c) => DropdownMenuItem<int?>(
                                  value: c.id,
                                  child: Text('${c.name} (#${c.id})'),
                                ),
                              ),
                            ],
                            onChanged: (v) {
                              _customerId = v;
                              _reload();
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _pickRange,
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _range == null
                            ? 'Date'
                            : '${_fmt(_range!.start)} to ${_fmt(_range!.end)}',
                      ),
                    ),
                    if (_filtersActive)
                      IconButton(
                        tooltip: 'Clear filters',
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.clear),
                      ),
                  ],
                ),
                if (_customerLoadError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Could not load customers: $_customerLoadError',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _loadCustomers,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Order>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        snapshot.error.toString().replaceFirst(
                          'Exception: ',
                          '',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
                final orders = snapshot.data!;
                if (orders.isEmpty) {
                  return const Center(child: Text('No orders found'));
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final o = orders[i];
                      return ListTile(
                        leading: CircleAvatar(child: Text('#${o.id}')),
                        title: Text(
                          o.customer?.name ?? 'Customer ${o.customerId}',
                        ),
                        subtitle: Text(
                          '${o.product?.name ?? 'Product ${o.productId}'} x ${o.quantity}',
                        ),
                        trailing: Text(
                          '\$${o.total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
