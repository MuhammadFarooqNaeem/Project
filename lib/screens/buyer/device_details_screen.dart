import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/mobile_model.dart';
import '../../providers/recommendation_provider.dart';
import '../../services/firestore_service.dart';
import 'reviews_screen.dart';
import 'add_review_screen.dart';

class DeviceDetailsScreen extends StatefulWidget {
  final MobileModel mobile;

  const DeviceDetailsScreen({super.key, required this.mobile});

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  Map<String, dynamic>? _specifications;
  bool _isLoadingSpecs = false;

  @override
  void initState() {
    super.initState();
    _loadSpecifications();
    _recordView();
  }

  Future<void> _loadSpecifications() async {
    if (widget.mobile.specifications != null) {
      setState(() => _specifications = widget.mobile.specifications);
      return;
    }

    setState(() => _isLoadingSpecs = true);
    // Specifications should be loaded from Firestore (cached by Cloud Function)
    // For now, we'll show a placeholder
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _isLoadingSpecs = false;
      _specifications = {
        'display': 'Loading...',
        'camera': 'Loading...',
        'battery': 'Loading...',
      };
    });
  }

  Future<void> _recordView() async {
    final recommendationProvider =
        Provider.of<RecommendationProvider>(context, listen: false);
    await recommendationProvider.recordDeviceView(widget.mobile.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.mobile.imageUrl != null
                  ? Image.network(
                      widget.mobile.imageUrl!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.smartphone, size: 100),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.mobile.manufacturer,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.mobile.modelName,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'PKR${widget.mobile.sellingPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Device Type
                  if (widget.mobile.deviceType != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.mobile.deviceType!,
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  
                  // Available Colors
                  if (widget.mobile.colors != null && widget.mobile.colors!.isNotEmpty) ...[
                    const Text(
                      'Available Colors',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.mobile.colors!.map((color) {
                        return Chip(
                          label: Text(color),
                          backgroundColor: Colors.grey.shade200,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ] else
                    const SizedBox(height: 16),

                  // Specifications Section
                  const Text(
                    'Specifications',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _isLoadingSpecs
                      ? const Center(child: CircularProgressIndicator())
                      : _specifications != null
                          ? _buildSpecificationsCard()
                          : const Text('Specifications not available'),

                  const SizedBox(height: 24),

                  // Reviews Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Reviews',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ReviewsScreen(deviceId: widget.mobile.id),
                            ),
                          );
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddReviewScreen(
                            deviceModel: widget.mobile.modelName,
                            deviceId: widget.mobile.id,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Write a Review'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecificationsCard() {
    if (_specifications == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSpecRow('Display', _specifications!['display'] ?? 'N/A'),
            const Divider(),
            _buildSpecRow('Camera', _specifications!['camera'] ?? 'N/A'),
            const Divider(),
            _buildSpecRow('Battery', _specifications!['battery'] ?? 'N/A'),
            if (_specifications!.containsKey('processor')) ...[
              const Divider(),
              _buildSpecRow(
                  'Processor', _specifications!['processor'] ?? 'N/A'),
            ],
            if (_specifications!.containsKey('storage')) ...[
              const Divider(),
              _buildSpecRow('Storage', _specifications!['storage'] ?? 'N/A'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(value),
      ],
    );
  }
}
