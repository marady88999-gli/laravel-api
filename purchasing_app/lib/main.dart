import 'package:flutter/material.dart';
import 'screens/customers_screen.dart';
import 'screens/Dashboard_screen.dart';
import 'screens/Inventory_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/products_screen.dart';
import 'widgets/squareup_logo.dart'; // ← បន្ថែមថ្មី

void main() {
  runApp(const PurchasingApp());
}

class PurchasingApp extends StatelessWidget {
  const PurchasingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF00897B); // ប្តូរពណ៌នៅទីនេះ

    return MaterialApp(
      title: 'SQUAREUP', // ← ប្តូរឈ្មោះ
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: seed,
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
            borderSide: const BorderSide(color: seed, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: seed,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: seed,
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

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF00897B);

    // Screens are rebuilt on each switch so data is always fresh.
    final screens = [
      const DashboardScreen(),
      const ProductsScreen(),
      const InventoryScreen(),
      const CustomersScreen(),
      const OrdersScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            groupAlignment: -0.4, // ប្តូរ -1.0 (លើ) ដល់ 1.0 (ក្រោម)
            labelType: NavigationRailLabelType.all,
            backgroundColor: Colors.white,
            minWidth: 90,
            indicatorColor: seed.withValues(alpha: 0.15),
            selectedIconTheme: const IconThemeData(color: seed),
            unselectedIconTheme: IconThemeData(color: Colors.grey.shade600),
            selectedLabelTextStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: seed,
            ),
            unselectedLabelTextStyle: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            // ← បន្ថែម logo + ឈ្មោះ នៅលើគេក្នុងម៉ឺនុយ
            leading: const Padding(
              padding: EdgeInsets.only(top: 40, bottom: 8),
              child: Column(
                children: [
                  SquareUpLogo(size: 48),
                  SizedBox(height: 8),
                  Text(
                    'SQUAREUP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: seed,
                    ),
                  ),
                ],
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: Text('Products'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.warehouse_outlined),
                selectedIcon: Icon(Icons.warehouse),
                label: Text('Inventory'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: Text('Customers'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: Text('Orders'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: screens[_index]),
        ],
      ),
    );
  }
}