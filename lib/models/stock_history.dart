import 'package:cloud_firestore/cloud_firestore.dart';

enum StockActionType {
  add,
  remove,
  update,
  priceChange,
}

class StockHistory {
  final String id;
  final String deviceModel;
  final String deviceId;
  final StockActionType actionType;
  final int quantityChange;
  final double? oldPrice;
  final double? newPrice;
  final String? notes;
  final DateTime timestamp;
  final String? performedBy;

  StockHistory({
    required this.id,
    required this.deviceModel,
    required this.deviceId,
    required this.actionType,
    required this.quantityChange,
    this.oldPrice,
    this.newPrice,
    this.notes,
    required this.timestamp,
    this.performedBy,
  });

  factory StockHistory.fromMap(Map<String, dynamic> map, String id) {
    return StockHistory(
      id: id,
      deviceModel: map['deviceModel'] ?? '',
      deviceId: map['deviceId'] ?? '',
      actionType: StockActionType.values.firstWhere(
        (e) => e.toString() == 'StockActionType.${map['actionType']}',
        orElse: () => StockActionType.update,
      ),
      quantityChange: map['quantityChange'] ?? 0,
      oldPrice: map['oldPrice'] != null ? (map['oldPrice'] as num).toDouble() : null,
      newPrice: map['newPrice'] != null ? (map['newPrice'] as num).toDouble() : null,
      notes: map['notes'],
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      performedBy: map['performedBy'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'deviceModel': deviceModel,
      'deviceId': deviceId,
      'actionType': actionType.toString().split('.').last,
      'quantityChange': quantityChange,
      'oldPrice': oldPrice,
      'newPrice': newPrice,
      'notes': notes,
      'timestamp': Timestamp.fromDate(timestamp),
      'performedBy': performedBy,
    };
  }
}

