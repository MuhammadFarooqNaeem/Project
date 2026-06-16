import 'package:flutter/material.dart';
import '../../models/review.dart';
import '../../services/firestore_service.dart';
import 'package:uuid/uuid.dart';

class AddReviewScreen extends StatefulWidget {
  final String deviceModel;
  final String deviceId;

  const AddReviewScreen({
    super.key,
    required this.deviceModel,
    required this.deviceId,
  });

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _commentController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  int _rating = 5;
  bool _isLoading = false;
  bool _isVerifying = false;

  @override
  void dispose() {
    _customerNameController.dispose();
    _contactNumberController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<bool> _verifyPurchase() async {
    if (_contactNumberController.text.trim().isEmpty) {
      return false;
    }

    setState(() => _isVerifying = true);
    try {
      final verified = await _firestoreService.verifyPurchase(
        _contactNumberController.text.trim(),
        widget.deviceId,
      );
      return verified;
    } catch (e) {
      return false;
    } finally {
      setState(() => _isVerifying = false);
    }
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Verify purchase before allowing review
      final verified = await _verifyPurchase();

      if (!verified && _contactNumberController.text.trim().isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Purchase verification failed. You can still submit a review, but it will not be marked as verified.',
              ),
              duration: Duration(seconds: 4),
            ),
          );
        }
      }

      final review = Review(
        id: const Uuid().v4(),
        deviceModel: widget.deviceModel,
        deviceId: widget.deviceId,
        customerName: _customerNameController.text.trim(),
        customerContact: _contactNumberController.text.trim().isEmpty
            ? null
            : _contactNumberController.text.trim(),
        rating: _rating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
        verified: verified,
      );

      await _firestoreService.addReview(review);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Write a Review'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.deviceModel,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Rating
              const Text(
                'Rating',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                      size: 40,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() => _rating = index + 1);
                    },
                  );
                }),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(
                  labelText: 'Your Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _contactNumberController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number (for verification)',
                  border: OutlineInputBorder(),
                  helperText:
                      'Enter the contact number used for purchase to verify your review',
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _commentController,
                decoration: const InputDecoration(
                  labelText: 'Your Review',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please write a review';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              if (_isVerifying)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit Review'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
