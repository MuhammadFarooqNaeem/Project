import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stock_provider.dart';
import '../../models/mobile_model.dart';
import 'add_mobile_screen.dart';
import 'update_mobile_screen.dart';
import 'stock_history_screen.dart';

class StockManagementScreen extends StatelessWidget {
  const StockManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stockProvider = Provider.of<StockProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          // Low Stock Alert Banner
          if (stockProvider.lowStockMobiles.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.orange.shade100,
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${stockProvider.lowStockMobiles.length} item(s) low on stock',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by model name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (query) {
                // Implement search functionality
              },
            ),
          ),

          // Stock List
          Expanded(
            child: stockProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : stockProvider.mobiles.isEmpty
                    ? const Center(
                        child: Text(
                            'No mobile models found. Add one to get started!'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: stockProvider.mobiles.length,
                        itemBuilder: (context, index) {
                          final mobile = stockProvider.mobiles[index];
                          return _buildMobileCard(
                              context, mobile, stockProvider);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddMobileScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Model'),
      ),
    );
  }

  Widget _buildMobileCard(
    BuildContext context,
    MobileModel mobile,
    StockProvider stockProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: mobile.isLowStock ? Colors.orange : Colors.blue,
          child: Text(
            mobile.manufacturer[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          mobile.modelName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manufacturer: ${mobile.manufacturer}'),
            Text('Stock: ${mobile.quantity} units'),
            Text('Price: PKR${mobile.sellingPrice.toStringAsFixed(2)}'),
            if (mobile.isLowStock)
              const Text(
                'LOW STOCK!',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'history',
              child: Row(
                children: [
                  Icon(Icons.history),
                  SizedBox(width: 8),
                  Text('History'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) async {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UpdateMobileScreen(mobile: mobile),
                ),
              );
            } else if (value == 'history') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StockHistoryScreen(deviceId: mobile.id),
                ),
              );
            } else if (value == 'delete') {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Model'),
                  content: Text(
                      'Are you sure you want to delete ${mobile.manufacturer} ${mobile.modelName}? This action cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                try {
                  await stockProvider.deleteMobileModel(mobile.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Model deleted successfully')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting model: $e')),
                    );
                  }
                }
              }
            }
          },
        ),
        isThreeLine: true,
      ),
    );
  }
}
