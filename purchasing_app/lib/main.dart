// lib/main.dart
import 'package:flutter/material.dart';
import 'package:purchasing_app/widgets/squareup_logo.dart';
import 'screens/customers_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/products_screen.dart';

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

  // ទំហំអេក្រង់ដែលចាប់ផ្តើមប្រើម៉ឺនុយខាងឆ្វេង (ក្រោមនេះប្រើម៉ឺនុយខាងក្រោម)
  static const double _wideBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    // Screens ត្រូវបង្កើតឡើងវិញរាល់ពេលប្តូរ ដើម្បីឲ្យទិន្នន័យថ្មីជានិច្ច
    final screens = [
      const DashboardScreen(),
      const ProductsScreen(),
      const InventoryScreen(),
      const CustomersScreen(),
      const OrdersScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;

        if (isWide) {
          // ===== អេក្រង់ធំ៖ ម៉ឺនុយនៅខាងឆ្វេង =====
          return Scaffold(
            body: Row(
              children: [
                _buildRail(),
                const VerticalDivider(width: 1),
                Expanded(child: screens[_index]),
              ],
            ),
          );
        }

        // ===== ទូរស័ព្ទ៖ ម៉ឺនុយនៅខាងក្រោម =====
        return Scaffold(
          body: SafeArea(child: screens[_index]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            backgroundColor: Colors.white,
            indicatorColor: kSeed.withValues(alpha: 0.15),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard, color: kSeed),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2, color: kSeed),
                label: 'Products',
              ),
              NavigationDestination(
                icon: Icon(Icons.warehouse_outlined),
                selectedIcon: Icon(Icons.warehouse, color: kSeed),
                label: 'Inventory',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people, color: kSeed),
                label: 'Customers',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long, color: kSeed),
                label: 'Orders',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRail() {
    // LayoutBuilder + scroll៖ ម៉ឺនុយមិនហៀរលើអេក្រង់ទាប
    return LayoutBuilder(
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
              unselectedIconTheme: IconThemeData(color: Colors.grey.shade600),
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
          ),
        ),
      ),
    );
  }
}