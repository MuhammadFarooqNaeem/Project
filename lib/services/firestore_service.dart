import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // REQUIRED for getting the user ID
import '../models/mobile_model.dart';
import '../models/payment_plan.dart';
import '../models/review.dart';
import '../models/stock_history.dart';
import './cloud_functions_service.dart'; // Included as per project plan dependencies

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Initialize CloudFunctionsService, assuming its file is available
  // If cloud_functions_service.dart is not fully implemented, this line may still compile.
  final CloudFunctionsService _cloudFunctions = CloudFunctionsService();

  // --- Environment and Pathing Configuration ---

  // Mandatory global variable provided by the environment
  static const String __app_id =
      String.fromEnvironment('APP_ID', defaultValue: 'default-app-id');

  // Determine the current authenticated user ID. This is set by the anonymous sign-in in main.dart.
  // Note: This relies on the signInAnonymously being called in main.dart.
  String get userId {
    return FirebaseAuth.instance.currentUser?.uid ?? 'anonymous_user';
  }

  // Helper function for private, user-specific data (e.g., payment records, stock history)
  String _getUserCollectionPath(String collectionName) {
    // Correct Path: /artifacts/{appId}/users/{userId}/{collectionName}
    return 'artifacts/$__app_id/users/$userId/$collectionName';
  }

  // Helper function for public data (e.g., mobile models, reviews)
  String _getPublicCollectionPath(String collectionName) {
    // Correct Path: /artifacts/{appId}/public/data/{collectionName}
    return 'artifacts/$__app_id/public/data/$collectionName';
  }

  // --- Stock Management ---

  Future<String> addMobileModel(MobileModel mobile) async {
    try {
      final collectionRef =
          _firestore.collection(_getPublicCollectionPath('mobiles'));

      final docRef = await collectionRef.add(mobile.toMap());
      final deviceId = docRef.id;

      // Trigger Cloud Function to fetch specs upon model addition (as per project plan)
      _cloudFunctions.triggerSpecFetch(
          deviceId, mobile.manufacturer, mobile.modelName);

      return deviceId;
    } catch (e) {
      print('FirestoreService Error (addMobileModel): $e');
      rethrow;
    }
  }

  Future<void> updateMobileModel(String id, MobileModel mobile) async {
    try {
      await _firestore
          .collection(_getPublicCollectionPath('mobiles'))
          .doc(id)
          .update(mobile.toMap());
    } catch (e) {
      print('FirestoreService Error (updateMobileModel): $e');
      rethrow;
    }
  }

  Future<void> deleteMobileModel(String id) async {
    try {
      await _firestore
          .collection(_getPublicCollectionPath('mobiles'))
          .doc(id)
          .delete();
    } catch (e) {
      print('FirestoreService Error (deleteMobileModel): $e');
      rethrow;
    }
  }

  Stream<List<MobileModel>> getMobileModels() {
    return _firestore
        .collection(_getPublicCollectionPath('mobiles'))
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MobileModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<MobileModel?> getMobileModelById(String id) async {
    final doc = await _firestore
        .collection(_getPublicCollectionPath('mobiles'))
        .doc(id)
        .get();
    if (doc.exists) {
      return MobileModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<List<MobileModel>> searchMobileModels(String query) async {
    final snapshot =
        await _firestore.collection(_getPublicCollectionPath('mobiles')).get();

    final normalizedQuery = query.toLowerCase();

    return snapshot.docs
        .map((doc) => MobileModel.fromMap(doc.data(), doc.id))
        .where((model) =>
            model.modelName.toLowerCase().contains(normalizedQuery) ||
            model.manufacturer.toLowerCase().contains(normalizedQuery))
        .toList();
  }

  // --- Stock History ---

  Future<void> addStockHistory(StockHistory history) async {
    try {
      // Stock history is private data for the seller's records
      await _firestore
          .collection(_getUserCollectionPath('stockHistory'))
          .add(history.toMap());
    } catch (e) {
      print('FirestoreService Error (addStockHistory): $e');
      rethrow;
    }
  }

  Stream<List<StockHistory>> getStockHistory([String? deviceId]) {
    Query query = _firestore.collection(_getUserCollectionPath('stockHistory'));

    if (deviceId != null) {
      query = query.where('deviceId', isEqualTo: deviceId);
    }

    // Sort by timestamp descending for latest history first
    // Note: orderBy() without an index can cause errors, but we use it here for correct data retrieval flow.
    return query
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              StockHistory.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // --- Payment Management (FIXED: Method renamed to match PaymentProvider) ---

  /// Implementation of the missing method: createPaymentPlan
  Future<String> createPaymentPlan(PaymentPlan plan) async {
    try {
      // Payment plans are user-specific business records
      final docRef = await _firestore
          .collection(_getUserCollectionPath('paymentPlans'))
          .add(plan.toMap());
      return docRef.id;
    } catch (e) {
      print('FirestoreService Error (createPaymentPlan): $e');
      rethrow;
    }
  }

  /// Implementation of the missing method: searchPaymentPlans
  Future<List<PaymentPlan>> searchPaymentPlans(String query) async {
    final normalizedQuery = query.toLowerCase();

    // Fetch all user plans and filter client-side for simplicity/avoiding index creation
    final snapshot = await _firestore
        .collection(_getUserCollectionPath('paymentPlans'))
        .get();

    return snapshot.docs
        .map((doc) => PaymentPlan.fromMap(doc.data(), doc.id))
        .where((plan) =>
            plan.customerName.toLowerCase().contains(normalizedQuery) ||
            (plan.contactNumber.contains(query)))
        .toList();
  }

  Future<void> updatePaymentPlan(String id, PaymentPlan plan) async {
    try {
      await _firestore
          .collection(_getUserCollectionPath('paymentPlans'))
          .doc(id)
          .update(plan.toMap());
    } catch (e) {
      print('FirestoreService Error (updatePaymentPlan): $e');
      rethrow;
    }
  }

  Stream<List<PaymentPlan>> getPaymentPlans() {
    return _firestore
        .collection(_getUserCollectionPath('paymentPlans'))
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PaymentPlan.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // --- Review Management ---

  Future<void> addReview(Review review) async {
    try {
      // Reviews are public data associated with the device model
      await _firestore
          .collection(_getPublicCollectionPath('reviews'))
          .add(review.toMap());
    } catch (e) {
      print('FirestoreService Error (addReview): $e');
      rethrow;
    }
  }

  Stream<List<Review>> getReviewsForDevice(String deviceId) {
    print('FirestoreService: Getting reviews for device: $deviceId');
    print('FirestoreService: Collection path: ${_getPublicCollectionPath('reviews')}');

    return _firestore
        .collection(_getPublicCollectionPath('reviews'))
        .where('deviceId', isEqualTo: deviceId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print('FirestoreService: Received ${snapshot.docs.length} review documents');
          try {
            final reviews = snapshot.docs
                .map((doc) {
                  print('FirestoreService: Processing review doc ${doc.id}');
                  print('FirestoreService: Doc data: ${doc.data()}');
                  return Review.fromMap(doc.data(), doc.id);
                })
          .toList();
            print('FirestoreService: Successfully parsed ${reviews.length} reviews');
            return reviews;
          } catch (e) {
            print('FirestoreService: Error parsing reviews: $e');
            return <Review>[];
          }
    });
  }

  Future<bool> verifyPurchase(String customerContact, String deviceId) async {
    final snapshot = await _firestore
        .collection(_getUserCollectionPath('paymentPlans'))
        .where('contactNumber', isEqualTo: customerContact)
        .where('deviceId', isEqualTo: deviceId)
        .where('isCompleted', isEqualTo: true)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  // --- Recommendation System Services ---

  /// Implementation of the missing method: recordDeviceView
  Future<void> recordDeviceView(String deviceId) async {
    try {
      // Record a view event for recommendation analytics (private collection)
      final viewRecord = {
        'deviceId': deviceId,
        'timestamp': FieldValue.serverTimestamp(),
        'userId': userId, // Use the authenticated user's ID
      };
      await _firestore
          .collection(_getUserCollectionPath('deviceViews'))
          .add(viewRecord);
    } catch (e) {
      print('FirestoreService Error (recordDeviceView): $e');
      // Do not rethrow; viewing a device shouldn't crash the app if logging fails
    }
  }

  // Analytics for Recommendations
  Future<List<Map<String, dynamic>>> getTopSellers({int days = 30}) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final snapshot = await _firestore
        .collection(_getUserCollectionPath('paymentPlans'))
        .where('purchaseDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(cutoffDate))
        .get();

    final Map<String, int> deviceCounts = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final deviceModel = data['deviceModel'] as String;
      deviceCounts[deviceModel] = (deviceCounts[deviceModel] ?? 0) + 1;
    }

    return deviceCounts.entries
        .map((e) => {'deviceModel': e.key, 'count': e.value})
        .toList()
      ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
  }
}
