import 'package:cloud_firestore/cloud_firestore.dart';

class MobileModel {
  final String id;
  final String modelName;
  final String manufacturer;
  final int quantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? imeiRange;
  final String? sku;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? specifications;
  final String? imageUrl;
  final List<String>? colors;
  final String? deviceType; // 'JV', 'no PTA', 'PTA approved'

  MobileModel({
    required this.id,
    required this.modelName,
    required this.manufacturer,
    required this.quantity,
    required this.purchasePrice,
    required this.sellingPrice,
    this.imeiRange,
    this.sku,
    required this.createdAt,
    this.updatedAt,
    this.specifications,
    this.imageUrl,
    this.colors,
    this.deviceType,
  });

  factory MobileModel.fromMap(Map<String, dynamic> map, String id) {
    return MobileModel(
      id: id,
      modelName: map['modelName'] ?? '',
      manufacturer: map['manufacturer'] ?? '',
      quantity: map['quantity'] ?? 0,
      purchasePrice: (map['purchasePrice'] ?? 0.0).toDouble(),
      sellingPrice: (map['sellingPrice'] ?? 0.0).toDouble(),
      imeiRange: map['imeiRange'],
      sku: map['sku'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      specifications: map['specifications'],
      imageUrl: map['imageUrl'],
      colors: map['colors'] != null ? List<String>.from(map['colors']) : null,
      deviceType: map['deviceType'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'modelName': modelName,
      'manufacturer': manufacturer,
      'quantity': quantity,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'imeiRange': imeiRange,
      'sku': sku,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'specifications': specifications,
      'imageUrl': imageUrl,
      'colors': colors,
      'deviceType': deviceType,
    };
  }

  MobileModel copyWith({
    String? id,
    String? modelName,
    String? manufacturer,
    int? quantity,
    double? purchasePrice,
    double? sellingPrice,
    String? imeiRange,
    String? sku,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? specifications,
    String? imageUrl,
    List<String>? colors,
    String? deviceType,
  }) {
    return MobileModel(
      id: id ?? this.id,
      modelName: modelName ?? this.modelName,
      manufacturer: manufacturer ?? this.manufacturer,
      quantity: quantity ?? this.quantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      imeiRange: imeiRange ?? this.imeiRange,
      sku: sku ?? this.sku,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      specifications: specifications ?? this.specifications,
      imageUrl: imageUrl ?? this.imageUrl,
      colors: colors ?? this.colors,
      deviceType: deviceType ?? this.deviceType,
    );
  }

  bool get isLowStock => quantity < 5;
}

