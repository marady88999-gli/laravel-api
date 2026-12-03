import 'dart:async';

import 'package:flutter/material.dart';

import '../models/customer.dart';
import '../services/api_service.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  late Future<List<Customer>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Customer>> _fetch() =>
      ApiService.getCustomers(search: _searchController.text);

 void _reload() {
  setState(() {
    _future = _fetch();
  });
}

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  Future<void> _refresh() async {
    _debounce?.cancel();
    final future = _fetch();
    setState(() => _future = future);
    await future;
  }

  Widget _messageView(Widget message) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: message),
          ),
        ],
      );

  Widget _buildCustomers(List<Customer> customers) {
    if (customers.isEmpty) {
      return _messageView(const Text('No customers found'));
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: customers.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final customer = customers[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(customer.name),
          subtitle: Text('${customer.phone}\n${customer.address}'),
          isThreeLine: true,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search name, phone or address',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Customer>>(
              future: _future,
              builder: (context, snapshot) {
                final Widget content;

                if (snapshot.connectionState == ConnectionState.waiting) {
                  content = _messageView(const CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  content = _messageView(
                    Padding(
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
                } else {
                  content = _buildCustomers(
                    snapshot.data ?? const <Customer>[],
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: content,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}