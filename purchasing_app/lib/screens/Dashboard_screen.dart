import 'package:flutter/material.dart';

import '../services/Fetch_list.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const lowStock = 20;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = Future.wait([
      fetchList('products'),
      fetchList('customers'),
      fetchList('orders'),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_load),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          final products = snap.data![0];
          final customers = snap.data![1];
          final orders = snap.data![2];

          final revenue = orders.fold<double>(
            0,
            (s, o) =>
                s + toNum(o['total'] ?? o['total_amount'] ?? o['total_price']),
          );
          final low =
              products.where((p) => toNum(p['stock']) <= lowStock).toList()
                ..sort(
                  (a, b) => toNum(a['stock']).compareTo(toNum(b['stock'])),
                );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _StatCard(
                    'Products',
                    '${products.length}',
                    Icons.inventory_2,
                    Colors.teal,
                  ),
                  _StatCard(
                    'Customers',
                    '${customers.length}',
                    Icons.people,
                    Colors.indigo,
                  ),
                  _StatCard(
                    'Orders',
                    '${orders.length}',
                    Icons.receipt_long,
                    Colors.orange,
                  ),
                  _StatCard(
                    'Revenue',
                    '\$${revenue.toStringAsFixed(2)}',
                    Icons.attach_money,
                    Colors.green,
                  ),
                  _StatCard(
                    'Low stock',
                    '${low.length}',
                    Icons.warning_amber,
                    Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Low stock products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (low.isEmpty) const Text('ទំនិញទាំងអស់គ្រប់គ្រាន់ ✅'),
              ...low.map(
                (p) => ListTile(
                  leading: const Icon(Icons.warning_amber, color: Colors.red),
                  title: Text('${p['name']}'),
                  trailing: Text('Stock: ${p['stock']}'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.grey)),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
