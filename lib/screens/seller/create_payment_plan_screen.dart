import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../providers/payment_provider.dart';
import '../../providers/stock_provider.dart';
import '../../models/payment_plan.dart';
import '../../models/mobile_model.dart'; // Ensure MobileModel is imported to use its properties

class CreatePaymentPlanScreen extends StatefulWidget {
  const CreatePaymentPlanScreen({super.key});

  @override
  State<CreatePaymentPlanScreen> createState() =>
      _CreatePaymentPlanScreenState();
}

class _CreatePaymentPlanScreenState extends State<CreatePaymentPlanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _totalPriceController = TextEditingController();
  final _downPaymentController = TextEditingController();
  final _monthlyInstallmentController = TextEditingController();

  // FIX: Define the missing controllers and state variables
  final _quantityController =
      TextEditingController(text: '1'); // 1. Quantity controller
  int _availableStock = 0; // 2. Available stock for the selected device
  double _pricePerUnit = 0.0; // 3. Price per unit for calculation
  // END FIX

  final DateTime _purchaseDate = DateTime.now();
  String? _selectedDeviceId;
  String? _selectedDeviceModel;
  String _paymentFrequency = 'monthly';
  bool _isLoading = false;

  @override
  void dispose() {
    _customerNameController.dispose();
    _contactNumberController.dispose();
    _totalPriceController.dispose();
    _downPaymentController.dispose();
    _monthlyInstallmentController.dispose();
    _quantityController.dispose(); // Dispose new controller
    super.dispose();
  }

  // Helper to update price and stock based on selected device
  void _updateDeviceDetails(MobileModel? mobile) {
    if (mobile != null) {
      _selectedDeviceModel = mobile.modelName;
      _selectedDeviceId = mobile.id;
      // Update the state variables
      _availableStock = mobile.quantity;
      _pricePerUnit = mobile.sellingPrice;

      // Recalculate total price when device changes
      _calculateTotalPrice();
    } else {
      _selectedDeviceModel = null;
      _selectedDeviceId = null;
      // Reset state variables
      _availableStock = 0;
      _pricePerUnit = 0.0;
      _totalPriceController.text = '';
    }
    setState(() {});
  }

  // Calculate total price based on price per unit and quantity
  void _calculateTotalPrice() {
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    if (_pricePerUnit > 0) {
      final newTotalPrice = _pricePerUnit * quantity;
      _totalPriceController.text = newTotalPrice.toStringAsFixed(2);
    } else {
      _totalPriceController.text = '';
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Final check on stock availability before proceeding
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    if (quantity > _availableStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Error: Quantity ($quantity) exceeds available stock ($_availableStock).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // FIX: StockProvider is automatically available via Provider.of in the build method
    // but needs to be fetched here for async operations
    final paymentProvider =
        Provider.of<PaymentProvider>(context, listen: false);
    final stockProvider = Provider.of<StockProvider>(context, listen: false);

    try {
      final totalPrice = double.tryParse(_totalPriceController.text) ?? 0.0;
      final downPayment = double.tryParse(_downPaymentController.text) ?? 0.0;
      final monthlyInstallment =
          double.tryParse(_monthlyInstallmentController.text) ?? 0.0;
      final remainingBalance = totalPrice - downPayment;

      if (remainingBalance < 0) {
        throw Exception('Down payment exceeds the total price.');
      }

      final nextDueDate = _purchaseDate.add(const Duration(days: 30));

      final newPlan = PaymentPlan(
        id: const Uuid().v4(),
        customerName: _customerNameController.text.trim(),
        contactNumber: _contactNumberController.text.trim(),
        purchaseDate: _purchaseDate,
        deviceModel: _selectedDeviceModel!,
        deviceId: _selectedDeviceId!,
        quantity: quantity, // <-- Passed the quantity
        totalPrice: totalPrice,
        downPayment: downPayment,
        monthlyInstallment: monthlyInstallment,
        paymentFrequency: _paymentFrequency,
        remainingBalance: remainingBalance,
        amountPaid: downPayment,
        nextDueDate: nextDueDate,
        createdAt: DateTime.now(),
      );

      // Pass the plan and the required StockProvider instance for stock reduction
      await paymentProvider.createPaymentPlan(newPlan,
          stockProvider: stockProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Payment plan created and stock reduced successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        final errorMessage = e.toString().contains('Exception:')
            ? e.toString().split('Exception:').last.trim()
            : 'An unexpected error occurred.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to create plan: $errorMessage'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the stock provider for available devices
    final stockProvider = Provider.of<StockProvider>(context);
    final mobileModels = stockProvider.mobiles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Payment Plan'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Device Selection Dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Select Device *',
                  border: OutlineInputBorder(),
                ),
                initialValue: _selectedDeviceId,
                items: mobileModels.map((mobile) {
                  return DropdownMenuItem(
                    value: mobile.id,
                    child: Text(
                        '${mobile.manufacturer} ${mobile.modelName} (Stock: ${mobile.quantity}, PKR${mobile.sellingPrice.toStringAsFixed(2)})'),
                  );
                }).toList(),
                onChanged: (value) {
                  final selectedMobile =
                      mobileModels.firstWhere((m) => m.id == value);
                  _updateDeviceDetails(selectedMobile);
                  _formKey.currentState?.validate();
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a device';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Quantity Field (The fix for batch buying)
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Quantity *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.numbers),
                  // Display available stock dynamically
                  suffixText: _selectedDeviceId != null
                      ? 'Available: $_availableStock'
                      : 'Select device first',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _calculateTotalPrice(); // Update total price whenever quantity changes
                  _formKey.currentState?.validate();
                },
                validator: (value) {
                  final quantity = int.tryParse(value ?? '0') ?? 0;
                  if (quantity <= 0) {
                    return 'Quantity must be at least 1';
                  }
                  if (_selectedDeviceId == null) {
                    return 'Select a device first';
                  }
                  // Validate against the current available stock
                  if (quantity > _availableStock) {
                    return 'Exceeds current stock ($_availableStock)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Total Price (Now calculated and read-only)
              TextFormField(
                controller: _totalPriceController,
                decoration: const InputDecoration(
                  labelText: 'Total Price (PKR)*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shopping_cart),
                ),
                keyboardType: TextInputType.number,
                readOnly: true,
                validator: (value) {
                  if (_selectedDeviceId == null) {
                    return 'Select a device and quantity first';
                  }
                  if (value == null || (double.tryParse(value) ?? 0) <= 0) {
                    return 'Total price must be calculated';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              const Text(
                'Customer Details',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue),
              ),
              const Divider(),

              // Customer Name
              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Contact Number
              TextFormField(
                controller: _contactNumberController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              const Text(
                'Payment Terms',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue),
              ),
              const Divider(),

              // Down Payment
              TextFormField(
                controller: _downPaymentController,
                decoration: const InputDecoration(
                  labelText: 'Down Payment (PKR)*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || (double.tryParse(value) ?? 0) < 0) {
                    return 'Please enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Monthly Installment
              TextFormField(
                controller: _monthlyInstallmentController,
                decoration: const InputDecoration(
                  labelText: 'Installment Amount (PKR)*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || (double.tryParse(value) ?? 0) <= 0) {
                    return 'Please enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Purchase Date
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today, color: Colors.blue),
                title: const Text('Purchase Date'),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy').format(_purchaseDate),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),

              // Payment Frequency Dropdown
              DropdownButtonFormField<String>(
                initialValue: _paymentFrequency,
                decoration: const InputDecoration(
                  labelText: 'Payment Frequency *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.repeat),
                ),
                items: const [
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                  DropdownMenuItem(
                      value: 'bi-weekly', child: Text('Bi-weekly')),
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _paymentFrequency = value);
                  }
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Create Payment Plan & Reduce Stock',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
