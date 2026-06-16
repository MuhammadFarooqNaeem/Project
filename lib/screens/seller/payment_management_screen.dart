import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment_plan.dart';
import 'create_payment_plan_screen.dart';
import 'record_payment_screen.dart';

class PaymentManagementScreen extends StatelessWidget {
  const PaymentManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          // Overdue Payments Alert Banner
          if (paymentProvider.overduePlans.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.red.shade100,
              child: Row(
                children: [
                  Icon(Icons.error, color: Colors.red.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${paymentProvider.overduePlans.length} overdue payment(s)',
                      style: TextStyle(
                        color: Colors.red.shade700,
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
                hintText: 'Search by customer name or contact...',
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
          
          // Payment Plans List
          Expanded(
            child: paymentProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : paymentProvider.paymentPlans.isEmpty
                    ? const Center(
                        child: Text('No payment plans found. Create one to get started!'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: paymentProvider.paymentPlans.length,
                        itemBuilder: (context, index) {
                          final plan = paymentProvider.paymentPlans[index];
                          return _buildPaymentPlanCard(context, plan, paymentProvider);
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
              builder: (context) => const CreatePaymentPlanScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Plan'),
      ),
    );
  }

  Widget _buildPaymentPlanCard(
    BuildContext context,
    PaymentPlan plan,
    PaymentProvider paymentProvider,
  ) {
    final isOverdue = plan.isOverdue;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      color: isOverdue ? Colors.red.shade50 : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOverdue ? Colors.red : Colors.blue,
          child: Text(
            plan.customerName[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          plan.customerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device: ${plan.deviceModel}'),
            Text('Contact: ${plan.contactNumber}'),
            Text('Total: PKR${plan.totalPrice.toStringAsFixed(2)}'),
            Text('Paid: PKR${plan.amountPaid.toStringAsFixed(2)}'),
            Text(
              'Remaining: PKR${plan.remainingBalance.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Next Due: ${DateFormat('MMM dd, yyyy').format(plan.nextDueDate)}'),
            if (isOverdue)
              Text(
                'OVERDUE by ${plan.daysOverdue} day(s)',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.payment),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecordPaymentScreen(plan: plan),
              ),
            );
          },
          tooltip: 'Record Payment',
        ),
        isThreeLine: true,
      ),
    );
  }
}

