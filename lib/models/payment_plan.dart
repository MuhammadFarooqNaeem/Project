import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentPlan {
  final String id;
  final String customerName;
  final String contactNumber;
  final DateTime purchaseDate;
  final String deviceModel;
  final String deviceId; // IMEI or SKU
  final int quantity;
  final double totalPrice;
  final double downPayment;
  final double monthlyInstallment;
  final String paymentFrequency; // weekly, bi-weekly, monthly
  final double remainingBalance;
  final double amountPaid;
  final DateTime? lastPaymentDate;
  final DateTime nextDueDate;
  final bool isCompleted;
  final DateTime createdAt;

  PaymentPlan({
    required this.id,
    required this.customerName,
    required this.contactNumber,
    required this.purchaseDate,
    required this.deviceModel,
    required this.deviceId,
    required this.quantity,
    required this.totalPrice,
    required this.downPayment,
    required this.monthlyInstallment,
    required this.paymentFrequency,
    required this.remainingBalance,
    required this.amountPaid,
    this.lastPaymentDate,
    required this.nextDueDate,
    this.isCompleted = false,
    required this.createdAt,
  });

  factory PaymentPlan.fromMap(Map<String, dynamic> map, String id) {
    return PaymentPlan(
      id: id,
      customerName: map['customerName'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      purchaseDate: (map['purchaseDate'] as Timestamp).toDate(),
      deviceModel: map['deviceModel'] ?? '',
      deviceId: map['deviceId'] ?? '',
      quantity: map['quantity'] ?? 1,
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
      downPayment: (map['downPayment'] ?? 0.0).toDouble(),
      monthlyInstallment: (map['monthlyInstallment'] ?? 0.0).toDouble(),
      paymentFrequency: map['paymentFrequency'] ?? 'monthly',
      remainingBalance: (map['remainingBalance'] ?? 0.0).toDouble(),
      amountPaid: (map['amountPaid'] ?? 0.0).toDouble(),
      lastPaymentDate: map['lastPaymentDate'] != null
          ? (map['lastPaymentDate'] as Timestamp).toDate()
          : null,
      nextDueDate: (map['nextDueDate'] as Timestamp).toDate(),
      isCompleted: map['isCompleted'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerName': customerName,
      'contactNumber': contactNumber,
      'purchaseDate': Timestamp.fromDate(purchaseDate),
      'deviceModel': deviceModel,
      'deviceId': deviceId,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'downPayment': downPayment,
      'monthlyInstallment': monthlyInstallment,
      'paymentFrequency': paymentFrequency,
      'remainingBalance': remainingBalance,
      'amountPaid': amountPaid,
      'lastPaymentDate':
          lastPaymentDate != null ? Timestamp.fromDate(lastPaymentDate!) : null,
      'nextDueDate': Timestamp.fromDate(nextDueDate),
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Calculated property to check if the payment is overdue and not yet completed.
  bool get isOverdue => DateTime.now().isAfter(nextDueDate) && !isCompleted;

  /// Calculated property to find the number of days the payment is overdue.
  /// Returns 0 if not overdue or if the plan is completed.
  int get daysOverdue {
    if (isOverdue) {
      final difference = DateTime.now().difference(nextDueDate);
      // Ensure we only return positive days for overdue plans
      return difference.inDays > 0 ? difference.inDays : 0;
    }
    return 0;
  }
}
