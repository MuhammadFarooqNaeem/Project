import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stock_provider.dart';
import '../../providers/payment_provider.dart';
import 'stock_management_screen.dart';
import 'payment_management_screen.dart';
import 'profit_reports_screen.dart';

class SellerDashboard extends StatefulWidget {
  const SellerDashboard({super.key});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final stockProvider = Provider.of<StockProvider>(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showAlerts(context, stockProvider, paymentProvider),
            tooltip: 'Alerts',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          StockManagementScreen(),
          PaymentManagementScreen(),
          ProfitReportsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Stock',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment),
            label: 'Payments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Reports',
          ),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Stock Management';
      case 1:
        return 'Payment Management';
      case 2:
        return 'Profit Reports';
      default:
        return 'Seller Dashboard';
    }
  }

  void _showAlerts(
    BuildContext context,
    StockProvider stockProvider,
    PaymentProvider paymentProvider,
  ) {
    final lowStockCount = stockProvider.lowStockMobiles.length;
    final overdueCount = paymentProvider.overduePlans.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alerts'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lowStockCount > 0)
              ListTile(
                leading: const Icon(Icons.warning, color: Colors.orange),
                title: Text('$lowStockCount Low Stock Items'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 0);
                },
              ),
            if (overdueCount > 0)
              ListTile(
                leading: const Icon(Icons.error, color: Colors.red),
                title: Text('$overdueCount Overdue Payments'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 1);
                },
              ),
            if (lowStockCount == 0 && overdueCount == 0)
              const Text('No alerts at this time'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

