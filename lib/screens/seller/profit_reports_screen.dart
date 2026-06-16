import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/payment_provider.dart';
import '../../providers/stock_provider.dart';
import '../../models/payment_plan.dart';
import '../../models/mobile_model.dart';

class ProfitReportsScreen extends StatefulWidget {
  const ProfitReportsScreen({super.key});

  @override
  State<ProfitReportsScreen> createState() => _ProfitReportsScreenState();
}

class _ProfitReportsScreenState extends State<ProfitReportsScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  Map<String, dynamic> _calculateProfit(
    List<PaymentPlan> plans,
    List<MobileModel> mobiles,
  ) {
    double totalRevenue = 0;
    double totalCost = 0;
    int totalSales = 0;

    final completedPlans = plans.where((p) => p.isCompleted).toList();

    for (final plan in completedPlans) {
      if (plan.purchaseDate.isAfter(_startDate.subtract(const Duration(days: 1))) &&
          plan.purchaseDate.isBefore(_endDate.add(const Duration(days: 1)))) {
        totalRevenue += plan.totalPrice;
        totalSales += plan.quantity;

        // Find the mobile model to get purchase price
        try {
          final mobile = mobiles.firstWhere((m) => m.id == plan.deviceId);
          totalCost += mobile.purchasePrice * plan.quantity;
        } catch (e) {
          // Mobile model not found - skip cost calculation
        }
      }
    }

    final profit = totalRevenue - totalCost;
    final profitMargin = totalRevenue > 0 ? (profit / totalRevenue * 100) : 0;

    return {
      'totalRevenue': totalRevenue,
      'totalCost': totalCost,
      'profit': profit,
      'profitMargin': profitMargin,
      'totalSales': totalSales,
      'completedPlans': completedPlans.length,
    };
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final stockProvider = Provider.of<StockProvider>(context);

    final stats = _calculateProfit(
      paymentProvider.paymentPlans,
      stockProvider.mobiles,
    );

    final currencyFormat = NumberFormat.currency(symbol: 'PKR');

    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date Range Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Date Range',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _selectStartDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Start Date',
                                border: OutlineInputBorder(),
                              ),
                              child: Text(DateFormat('yyyy-MM-dd').format(_startDate)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: _selectEndDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'End Date',
                                border: OutlineInputBorder(),
                              ),
                              child: Text(DateFormat('yyyy-MM-dd').format(_endDate)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Revenue Card
            _buildStatCard(
              context,
              title: 'Total Revenue',
              value: currencyFormat.format(stats['totalRevenue']),
              icon: Icons.attach_money,
              color: Colors.green,
            ),
            const SizedBox(height: 16),

            // Cost Card
            _buildStatCard(
              context,
              title: 'Total Cost',
              value: currencyFormat.format(stats['totalCost']),
              icon: Icons.shopping_cart,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),

            // Profit Card
            _buildStatCard(
              context,
              title: 'Net Profit',
              value: currencyFormat.format(stats['profit']),
              icon: Icons.trending_up,
              color: stats['profit'] >= 0 ? Colors.blue : Colors.red,
            ),
            const SizedBox(height: 16),

            // Profit Margin Card
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.percent, size: 40, color: Colors.blue.shade700),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Profit Margin',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            '${stats['profitMargin'].toStringAsFixed(2)}%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sales Stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sales Statistics',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMiniStat(
                          'Total Sales',
                          stats['totalSales'].toString(),
                          Icons.shopping_bag,
                        ),
                        _buildMiniStat(
                          'Completed Plans',
                          stats['completedPlans'].toString(),
                          Icons.check_circle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required MaterialColor color,
  }) {
    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: color.shade700),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Colors.blue.shade700),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade700,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

