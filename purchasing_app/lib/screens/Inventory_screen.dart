import 'package:flutter/material.dart';

import '../services/Fetch_list.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  static const lowStock = 20;
  late Future<List<Map<String, dynamic>>> _future;
  String _query = '';
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _future = fetchList('products');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _future = fetchList('products')),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }

          final all = snap.data!;
          final totalValue = all.fold<double>(
            0,
            (sum, product) =>
                sum + toNum(product['stock']) * toNum(product['price']),
          );
          final totalUnits = all.fold<double>(
            0,
            (sum, product) => sum + toNum(product['stock']),
          );

          final items = all.where((product) {
            final stock = toNum(product['stock']);
            final matchesName = '${product['name']}'
                .toLowerCase()
                .contains(_query.toLowerCase());
            final matchesFilter = _filter == 'all' ||
                (_filter == 'low' && stock > 0 && stock <= lowStock) ||
                (_filter == 'out' && stock <= 0);
            return matchesName && matchesFilter;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _Summary(
                        'Total units',
                        totalUnits.toStringAsFixed(0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Summary(
                        'Stock value',
                        '\$${totalValue.toStringAsFixed(2)}',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search product name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in const {
                        'all': 'All',
                        'low': 'Low stock',
                        'out': 'Out of stock',
                      }.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(filter.value),
                            selected: _filter == filter.key,
                            onSelected: (_) =>
                                setState(() => _filter = filter.key),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final product = items[index];
                    final stock = toNum(product['stock']);
                    final Color color = stock > 0
                        ? stock <= lowStock
                            ? Colors.orange
                            : Colors.teal
                        : Colors.red;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(Icons.inventory_2, color: color),
                      ),
                      title: Text('${product['name']}'),
                      subtitle: LinearProgressIndicator(
                        value: (stock / 200).clamp(0.0, 1.0),
                        color: color,
                        backgroundColor: Colors.grey.shade200,
                      ),
                      trailing: Text(
                        '${stock.toStringAsFixed(0)} pcs',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final String label;
  final String value;

  const _Summary(this.label, this.value);

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey)),
              Text(
                value,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
}