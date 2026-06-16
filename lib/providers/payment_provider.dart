import 'package:flutter/foundation.dart';
import '../models/payment_plan.dart';
import '../services/firestore_service.dart';
import 'stock_provider.dart'; // REQUIRED: Import the StockProvider

class PaymentProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<PaymentPlan> _paymentPlans = [];
  bool _isLoading = false;

  List<PaymentPlan> get paymentPlans => _paymentPlans;
  List<PaymentPlan> get overduePlans =>
      _paymentPlans.where((p) => p.isOverdue).toList();
  bool get isLoading => _isLoading;

  PaymentProvider() {
    loadPaymentPlans();
  }

  Future<void> loadPaymentPlans() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Using stream listener for real-time updates
      _firestoreService.getPaymentPlans().listen((plans) {
        _paymentPlans = plans;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // FIX: Added required StockProvider parameter and implemented stock reduction.
  Future<String> createPaymentPlan(
    PaymentPlan plan, {
    required StockProvider stockProvider, // Added StockProvider parameter
  }) async {
    try {
      // 1. Reduce Stock first. If this fails (e.g., due to insufficient stock),
      // the error will be caught and the payment plan won't be created.
      await stockProvider.sellDevice(
        plan.deviceId,
        plan.quantity,
      );

      // 2. Create the Payment Plan in Firestore
      final id = await _firestoreService.createPaymentPlan(plan);
      return id;
    } catch (e) {
      // Propagate the error up to the UI
      rethrow;
    }
  }

  Future<void> recordPayment(String planId, double amount) async {
    try {
      final plan = _paymentPlans.firstWhere((p) => p.id == planId);

      double newAmountPaid = plan.amountPaid + amount;
      double newRemainingBalance = plan.remainingBalance - amount;
      bool isCompleted = newRemainingBalance <= 0;

      // Calculate next due date
      DateTime newNextDueDate = plan.nextDueDate;

      if (!isCompleted) {
        switch (plan.paymentFrequency) {
          case 'weekly':
            newNextDueDate = plan.nextDueDate.add(const Duration(days: 7));
            break;
          case 'bi-weekly':
            newNextDueDate = plan.nextDueDate.add(const Duration(days: 14));
            break;
          case 'monthly':
            // Simple logic to advance by one month
            newNextDueDate = DateTime(
              plan.nextDueDate.year,
              plan.nextDueDate.month + 1,
              plan.nextDueDate.day,
            );
            break;
        }
      }

      final updatedPlan = PaymentPlan(
        id: plan.id,
        customerName: plan.customerName,
        contactNumber: plan.contactNumber,
        purchaseDate: plan.purchaseDate,
        deviceModel: plan.deviceModel,
        deviceId: plan.deviceId,
        quantity: plan.quantity, // Preserve the quantity
        totalPrice: plan.totalPrice,
        downPayment: plan.downPayment,
        monthlyInstallment: plan.monthlyInstallment,
        paymentFrequency: plan.paymentFrequency,
        remainingBalance: newRemainingBalance,
        amountPaid: newAmountPaid,
        lastPaymentDate: DateTime.now(),
        nextDueDate: newNextDueDate,
        isCompleted: isCompleted,
        createdAt: plan.createdAt,
      );

      await _firestoreService.updatePaymentPlan(planId, updatedPlan);
    } catch (e) {
      rethrow;
    }
  }
}
