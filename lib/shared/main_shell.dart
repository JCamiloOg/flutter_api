import 'package:flutter/material.dart';
import 'package:flutter_api/features/bills/bills_screen.dart';
import 'package:flutter_api/features/clients/client_screen.dart';
import 'package:flutter_api/features/suppliers/suppliers_screen.dart';
import 'package:flutter_api/features/suppliers_category/suppliers_category_screen.dart';
import 'package:flutter_api/features/users/users_screen.dart';
import 'package:flutter_api/shared/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    BillsScreen(),
    ClientScreen(),
    SuppliersScreen(),
    SuppliersCategoryScreen(),
    UsersScreen(),
  ];

  void onTap(int idx) {
    setState(() {
      _selectedIndex = idx;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: onTap,
        backgroundColor: context.colors.appSurfaceAlt,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Gastos',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Clientes'),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Proveedores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categorías',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Usuarios'),
        ],
      ),
      body: _screens[_selectedIndex],
    );
  }
}
