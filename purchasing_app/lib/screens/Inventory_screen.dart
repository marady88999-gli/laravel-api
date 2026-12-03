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
  String _filter = 'all'; // all | low | out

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
      body: FutureBuilder(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('${snap.error}'));

          final all = snap.data!;
          final totalValue = all.fold<double>(
            0,
            (s, p) => s + toNum(p['stock']) * toNum(p['price']),
          );
          final totalUnits = all.fold<double>(
            0,
            (s, p) => s + toNum(p['stock']),
          );

          final items = all.where((p) {
            final stock = toNum(p['stock']);
            final okName = '${p['name']}'.toLowerCase().contains(
              _query.toLowerCase(),
            );
            final okFilter =
                _filter == 'all' ||
                (_filter == 'low' && stock > 0 && stock <= lowStock) ||
                (_filter == 'out' && stock <= 0);
            return okName && okFilter;
          }).toList();

          return Column(
            children: <Widget>[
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
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in const {
                        'all': 'All',
                        'low': 'Low stock',
                        'out': 'Out of stock',
                      }.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f.value),
                            selected: _filter == f.key,
                            onSelected: (_) => setState(() => _filter = f.key),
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
                  itemBuilder: (_, i) {
                    final p = items[i];
                    final stock = toNum(p['stock']);
                    final Color color = stock <= 0
                        ? Colors.red
                        : stock <= lowStock
                        ? Colors.orange
                        : Colors.teal;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(Icons.inventory_2, color: color),
                      ),
                      title: Text('${p['name']}'),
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
  final String label, value;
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
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );
}
