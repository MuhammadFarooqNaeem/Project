import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stock_provider.dart';
import '../../models/stock_history.dart';
import 'package:intl/intl.dart';

class StockHistoryScreen extends StatelessWidget {
  final String? deviceId;

  const StockHistoryScreen({super.key, this.deviceId});

  @override
  Widget build(BuildContext context) {
    final stockProvider = Provider.of<StockProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(deviceId != null ? 'Stock History' : 'All Stock History'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<StockHistory>>(
        stream: stockProvider.stockHistory.isNotEmpty
            ? Stream.value(stockProvider.stockHistory)
            : null,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No stock history available'));
          }

          final history = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: _getActionIcon(item.actionType),
                  title: Text(item.deviceModel),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Action: ${_getActionText(item.actionType)}'),
                      if (item.quantityChange != 0)
                        Text(
                          'Quantity Change: ${item.quantityChange > 0 ? "+" : ""}${item.quantityChange}',
                          style: TextStyle(
                            color: item.quantityChange > 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      if (item.oldPrice != null && item.newPrice != null)
                        Text(
                          'Price: PKR${item.oldPrice!.toStringAsFixed(2)} → PKR${item.newPrice!.toStringAsFixed(2)}',
                        ),
                      if (item.notes != null) Text('Notes: ${item.notes}'),
                      Text(
                        DateFormat('MMM dd, yyyy HH:mm').format(item.timestamp),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _getActionIcon(StockActionType actionType) {
    switch (actionType) {
      case StockActionType.add:
        return const Icon(Icons.add_circle, color: Colors.green);
      case StockActionType.remove:
        return const Icon(Icons.remove_circle, color: Colors.red);
      case StockActionType.priceChange:
        return const Icon(Icons.attach_money, color: Colors.orange);
      case StockActionType.update:
        return const Icon(Icons.edit, color: Colors.blue);
    }
  }

  String _getActionText(StockActionType actionType) {
    switch (actionType) {
      case StockActionType.add:
        return 'Stock Added';
      case StockActionType.remove:
        return 'Stock Removed';
      case StockActionType.priceChange:
        return 'Price Changed';
      case StockActionType.update:
        return 'Stock Updated';
    }
  }
}

