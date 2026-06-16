import 'package:cloud_functions/cloud_functions.dart';
import 'dart:convert';

class CloudFunctionsService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Fetches device specifications from GSM Arena via Cloud Function
  Future<Map<String, dynamic>?> fetchDeviceSpecifications(
    String manufacturer,
    String modelName,
  ) async {
    try {
      final callable = _functions.httpsCallable('fetchDeviceSpecs');
      final result = await callable.call({
        'manufacturer': manufacturer,
        'modelName': modelName,
      });

      return result.data as Map<String, dynamic>?;
    } catch (e) {
      print('Error fetching device specifications: $e');
      return null;
    }
  }

  /// Triggers specification fetch when a new device is added
  Future<void> triggerSpecFetch(
      String deviceId, String manufacturer, String modelName) async {
    try {
      final callable = _functions.httpsCallable('triggerSpecFetch');
      await callable.call({
        'deviceId': deviceId,
        'manufacturer': manufacturer,
        'modelName': modelName,
      });
    } catch (e) {
      print('Error triggering spec fetch: $e');
    }
  }

  /// Gets AI recommendations based on user behavior
  Future<List<String>> getRecommendations({
    String? userId,
    List<String>? viewedDevices,
  }) async {
    try {
      final callable = _functions.httpsCallable('getRecommendations');
      final result = await callable.call({
        'userId': userId,
        'viewedDevices': viewedDevices,
      });

      final data = result.data as Map<String, dynamic>?;
      if (data != null && data['recommendations'] != null) {
        return List<String>.from(data['recommendations']);
      }
      return [];
    } catch (e) {
      print('Error getting recommendations: $e');
      return [];
    }
  }
}
