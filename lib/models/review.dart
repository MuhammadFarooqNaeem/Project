import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String deviceModel;
  final String deviceId;
  final String customerName;
  final String? customerContact;
  final int rating; // 1-5
  final String comment;
  final DateTime createdAt;
  final bool verified; // Whether purchase is verified

  Review({
    required this.id,
    required this.deviceModel,
    required this.deviceId,
    required this.customerName,
    this.customerContact,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.verified = false,
  });

  factory Review.fromMap(Map<String, dynamic> map, String id) {
    try {
      DateTime createdAt;
      if (map['createdAt'] is Timestamp) {
        createdAt = (map['createdAt'] as Timestamp).toDate();
      } else if (map['createdAt'] is DateTime) {
        createdAt = map['createdAt'] as DateTime;
      } else {
        print('Review.fromMap: Invalid createdAt type: ${map['createdAt'].runtimeType}');
        createdAt = DateTime.now();
      }

    return Review(
      id: id,
      deviceModel: map['deviceModel'] ?? '',
      deviceId: map['deviceId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerContact: map['customerContact'],
      rating: map['rating'] ?? 0,
      comment: map['comment'] ?? '',
        createdAt: createdAt,
      verified: map['verified'] ?? false,
    );
    } catch (e) {
      print('Review.fromMap: Error parsing review $id: $e');
      print('Review.fromMap: Raw data: $map');
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'deviceModel': deviceModel,
      'deviceId': deviceId,
      'customerName': customerName,
      'customerContact': customerContact,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'verified': verified,
    };
  }
}

