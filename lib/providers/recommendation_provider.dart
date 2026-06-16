import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../services/cloud_functions_service.dart';
import '../models/mobile_model.dart';

class RecommendationProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final CloudFunctionsService _cloudFunctionsService = CloudFunctionsService();
  List<MobileModel> _recommendations = [];
  List<MobileModel> _topSellers = [];
  List<MobileModel> _trendingDevices = [];
  List<MobileModel> _highStockDevices = [];
  bool _isLoading = false;

  List<MobileModel> get recommendations => _recommendations;
  List<MobileModel> get topSellers => _topSellers;
  List<MobileModel> get trendingDevices => _trendingDevices;
  List<MobileModel> get highStockDevices => _highStockDevices;
  bool get isLoading => _isLoading;

  Future<void> loadRecommendations(List<MobileModel> allMobiles) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // Phase 1: Simple content-based filtering
      await _loadTopSellers(allMobiles);
      await _loadTrendingDevices(allMobiles);
      _loadHighStockDevices(allMobiles);
      
      // Combine recommendations
      _recommendations = [
        ..._topSellers.take(5),
        ..._trendingDevices.take(5),
        ..._highStockDevices.take(5),
      ];
      
      // Remove duplicates
      _recommendations = _recommendations.toSet().toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _loadTopSellers(List<MobileModel> allMobiles) async {
    try {
      final topSellersData = await _firestoreService.getTopSellers();
      final topSellerModels = topSellersData.map((data) {
        return allMobiles.firstWhere(
          (m) => m.modelName == data['deviceModel'],
          orElse: () => allMobiles.first,
        );
      }).toList();
      
      _topSellers = topSellerModels;
    } catch (e) {
      _topSellers = [];
    }
  }

  Future<void> _loadTrendingDevices(List<MobileModel> allMobiles) async {
    // This would typically use device view tracking
    // For now, we'll use a simple implementation
    _trendingDevices = allMobiles.where((m) => m.quantity > 0).take(10).toList();
  }

  void _loadHighStockDevices(List<MobileModel> allMobiles) {
    _highStockDevices = allMobiles
        .where((m) => m.quantity > 10)
        .toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
  }

  Future<void> recordDeviceView(String deviceId) async {
    await _firestoreService.recordDeviceView(deviceId);
  }

  // Phase 2: Advanced collaborative filtering
  Future<void> loadAdvancedRecommendations({
    String? userId,
    List<String>? viewedDevices,
  }) async {
    try {
      final deviceIds = await _cloudFunctionsService.getRecommendations(
        userId: userId,
        viewedDevices: viewedDevices,
      );
      
      // Fetch mobile models for recommended device IDs
      // This would be implemented based on the actual device ID structure
    } catch (e) {
      print('Error loading advanced recommendations: $e');
    }
  }
}

