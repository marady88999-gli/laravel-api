import 'package:flutter/material.dart';
import 'screens/customers_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_screen.dart'; // file name must be lowercase: inventory_screen.dart
import 'screens/orders_screen.dart';
import 'screens/products_screen.dart';
import 'widgets/squareup_logo.dart';

const String kAppName = 'SQUAREUP'; // ប្តូរឈ្មោះកម្មវិធីនៅទីនេះកន្លែងតែមួយ
const Color kSeed = Color(0xFF00897B); // ប្តូរពណ៌នៅទីនេះ

void main() {
  runApp(const PurchasingApp());
}

class PurchasingApp extends StatelessWidget {
  const PurchasingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kSeed),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: kSeed,
          foregroundColor: Colors.white,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kSeed, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kSeed,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: kSeed,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _items = <({IconData icon, IconData selectedIcon, String label})>[
    (icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: 'Dashboard'),
    (icon: Icons.inventory_2_outlined, selectedIcon: Icons.inventory_2, label: 'Products'),
    (icon: Icons.warehouse_outlined, selectedIcon: Icons.warehouse, label: 'Inventory'),
    (icon: Icons.people_outline, selectedIcon: Icons.people, label: 'Customers'),
    (icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long, label: 'Orders'),
  ];

  @override
  Widget build(BuildContext context) {
    // Screens are rebuilt on each switch so data is always fresh.
    final screens = [
      const DashboardScreen(),
      const ProductsScreen(),
      const InventoryScreen(),
      const CustomersScreen(),
      const OrdersScreen(),
    ];

    // Phone (narrow): bottom bar.  Tablet / Windows (wide): side menu.
    final wide = MediaQuery.of(context).size.width >= 700;

    if (!wide) {
      return Scaffold(
        body: screens[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: Colors.white,
          indicatorColor: kSeed.withValues(alpha: 0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            for (final item in _items)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon, color: kSeed),
                label: item.label,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          // LayoutBuilder + scroll: the menu never overflows on short screens
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    groupAlignment: -0.4, // ប្តូរ -1.0 (លើ) ដល់ 1.0 (ក្រោម)
                    labelType: NavigationRailLabelType.all,
                    backgroundColor: Colors.white,
                    minWidth: 90,
                    indicatorColor: kSeed.withValues(alpha: 0.15),
                    selectedIconTheme: const IconThemeData(color: kSeed),
                    unselectedIconTheme:
                        IconThemeData(color: Colors.grey.shade600),
                    selectedLabelTextStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: kSeed,
                    ),
                    unselectedLabelTextStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    // logo + ឈ្មោះ នៅលើគេក្នុងម៉ឺនុយ
                    leading: const Padding(
                      padding: EdgeInsets.only(top: 40, bottom: 8),
                      child: Column(
                        children: [
                          SquareUpLogo(size: 56),
                          SizedBox(height: 8),
                          Text(
                            kAppName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                              color: kSeed,
                            ),
                          ),
                        ],
                      ),
                    ),
                    destinations: [
                      for (final item in _items)
                        NavigationRailDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: Text(item.label),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: screens[_index]),
        ],
      ),
    );
  }
}