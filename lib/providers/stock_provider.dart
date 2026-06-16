import 'package:flutter/foundation.dart';
import '../models/mobile_model.dart';
import '../models/stock_history.dart';
import '../services/firestore_service.dart';

class StockProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<MobileModel> _mobiles = [];
  List<StockHistory> _stockHistory = [];
  bool _isLoading = false;

  List<MobileModel> get mobiles => _mobiles;
  // Low stock is defined as less than 5 units.
  List<MobileModel> get lowStockMobiles =>
      _mobiles.where((m) => m.quantity < 5).toList();
  List<StockHistory> get stockHistory => _stockHistory;
  bool get isLoading => _isLoading;

  StockProvider() {
    loadMobiles();
    loadStockHistory();
  }

  Future<void> loadMobiles() async {
    // Only set loading state if data is empty to prevent flicker on background updates
    if (_mobiles.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      // Using stream listener for real-time updates
      _firestoreService.getMobileModels().listen((mobiles) {
        _mobiles = mobiles;
        _isLoading = false;
        notifyListeners();
      }, onError: (e) {
        // Handle stream errors
        print('Error loading mobiles stream: $e');
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      print('StockProvider Error (loadMobiles): $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadStockHistory() async {
    try {
      _firestoreService.getStockHistory().listen((history) {
        _stockHistory = history;
        notifyListeners();
      }, onError: (e) {
        print('Error loading stock history stream: $e');
      });
    } catch (e) {
      print('StockProvider Error (loadStockHistory): $e');
      rethrow;
    }
  }

  Future<String> addMobileModel(MobileModel mobile) async {
    try {
      final id = await _firestoreService.addMobileModel(mobile);

      // Add to stock history for initial stock
      await _firestoreService.addStockHistory(StockHistory(
        id: '',
        deviceModel: mobile.modelName,
        deviceId: id,
        actionType: StockActionType.add,
        quantityChange: mobile.quantity,
        oldPrice: null, // Initial stock has no old price
        newPrice: mobile.sellingPrice,
        notes: 'Initial stock added: ${mobile.quantity} unit(s)',
        timestamp: DateTime.now(),
      ));

      return id;
    } catch (e) {
      print('StockProvider Error (addMobileModel): $e');
      rethrow;
    }
  }

  /// Updates a mobile model and automatically logs the change in stock history.
  /// Optional parameters are used by specific functions like `sellDevice` to
  /// override the default history logging action/notes.
  Future<void> updateMobileModel(
    String id,
    MobileModel mobile, {
    String? historyNotesOverride,
    StockActionType? historyActionTypeOverride,
  }) async {
    try {
      // 1. Get the old mobile model data
      final oldMobile = _mobiles.firstWhere((m) => m.id == id);

      // 2. Perform the Firestore update
      await _firestoreService.updateMobileModel(id, mobile);

      // --- Stock History Logging Logic ---

      // Determine changes
      final int quantityChange = mobile.quantity - oldMobile.quantity;
      final bool priceChanged = mobile.sellingPrice != oldMobile.sellingPrice ||
          mobile.purchasePrice != oldMobile.purchasePrice;

      // Set default history values
      StockActionType actionType =
          historyActionTypeOverride ?? StockActionType.update;
      String notes = historyNotesOverride ?? 'Model updated.';

      if (quantityChange != 0) {
        // Quantity change takes precedence for action type if no override is provided
        if (historyActionTypeOverride == null) {
          actionType =
              quantityChange > 0 ? StockActionType.add : StockActionType.remove;
          notes =
              'Stock ${quantityChange > 0 ? 'added' : 'removed'}: ${quantityChange.abs()} unit(s).';
        }
      } else if (quantityChange == 0 && priceChanged) {
        // If quantity didn't change, but price did, log a price change
        actionType = StockActionType.priceChange;
        notes =
            'Price updated: Purchase Price ${oldMobile.purchasePrice.toStringAsFixed(2)} -> ${mobile.purchasePrice.toStringAsFixed(2)}, Selling Price ${oldMobile.sellingPrice.toStringAsFixed(2)} -> ${mobile.sellingPrice.toStringAsFixed(2)}.';
      } else if (quantityChange == 0 && !priceChanged) {
        // If nothing changed except non-trackable fields (specs/image/etc), log general update
        actionType = StockActionType.update;
        notes = 'Model details updated (e.g., specifications, image).';
      }

      // Log history only if a meaningful change happened OR if there's an override
      if (quantityChange != 0 ||
          priceChanged ||
          historyActionTypeOverride != null) {
        await _firestoreService.addStockHistory(StockHistory(
          id: '',
          deviceModel: mobile.modelName,
          deviceId: id,
          actionType: actionType,
          quantityChange: quantityChange,
          oldPrice: oldMobile.sellingPrice,
          newPrice: mobile.sellingPrice,
          notes: notes,
          timestamp: DateTime.now(),
        ));
      }
    } catch (e) {
      print('StockProvider Error (updateMobileModel): $e');
      rethrow;
    }
  }

  // Method to remove a mobile model (device)
  Future<void> deleteMobileModel(String id) async {
    try {
      final mobile = _mobiles.firstWhere((m) => m.id == id);

      // Log the removal before deletion
      await _firestoreService.addStockHistory(StockHistory(
        id: '',
        deviceModel: mobile.modelName,
        deviceId: id,
        actionType: StockActionType.remove,
        quantityChange:
            -mobile.quantity, // Log the entire remaining stock as removed
        notes:
            'Model retired/deleted. Remaining stock of ${mobile.quantity} unit(s) removed from system.',
        timestamp: DateTime.now(),
      ));

      await _firestoreService.deleteMobileModel(id);
    } catch (e) {
      print('StockProvider Error (deleteMobileModel): $e');
      rethrow;
    }
  }

  /// Decreases stock after a sale and logs the transaction.
  Future<void> sellDevice(String id, int quantity) async {
    try {
      final mobile = _mobiles.firstWhere((m) => m.id == id);

      if (mobile.quantity < quantity) {
        throw Exception('Not enough stock to complete the sale.');
      }

      final updatedMobile = mobile.copyWith(
        quantity: mobile.quantity - quantity,
        updatedAt: DateTime.now(),
      );

      // Update the model in Firestore, overriding the history logging to ensure
      // it is explicitly marked as a 'remove' due to a sale.
      await updateMobileModel(
        id,
        updatedMobile,
        historyActionTypeOverride: StockActionType.remove,
        historyNotesOverride: 'Sale transaction: $quantity unit(s) sold.',
      );
    } catch (e) {
      print('StockProvider Error (sellDevice): $e');
      rethrow;
    }
  }

  /// Increases stock after a purchase/restock and logs the transaction.
  Future<void> purchaseDevice(
      String id, int quantity, double newPurchasePrice) async {
    try {
      final mobile = _mobiles.firstWhere((m) => m.id == id);

      final updatedMobile = mobile.copyWith(
        quantity: mobile.quantity + quantity,
        purchasePrice:
            newPurchasePrice, // Update the purchase price if necessary
        updatedAt: DateTime.now(),
      );

      // Update the model in Firestore, overriding the history logging to ensure
      // it is explicitly marked as an 'add' due to a purchase/restock.
      await updateMobileModel(
        id,
        updatedMobile,
        historyActionTypeOverride: StockActionType.add,
        historyNotesOverride: 'Stock restocked: $quantity unit(s) purchased.',
      );
    } catch (e) {
      print('StockProvider Error (purchaseDevice): $e');
      rethrow;
    }
  }
}
