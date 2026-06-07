import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/core/widgets/custom_button.dart';
import 'package:laundry_app/core/widgets/custom_text_field.dart';
import 'package:laundry_app/models/order_model.dart';
import 'package:laundry_app/providers/order_provider.dart';
import 'package:laundry_app/providers/user_provider.dart';
import 'package:laundry_app/providers/promo_provider.dart';
import 'package:laundry_app/config/environment.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _promoController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  ServiceType _serviceType = ServiceType.washOnly;
  SoapPreference _soapPreference = SoapPreference.shopProvided;
  bool _requestPickup = false;
  bool _requestDelivery = false;
  DateTime? _pickupDate;
  DateTime? _deliveryDate;
  double _discount = 0;

  @override
  void dispose() {
    _weightController.dispose();
    _promoController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _weight => double.tryParse(_weightController.text) ?? 0;
  int get _loads => (_weight / Environment.maxMachineCapacityKg).ceil();
  double get _subtotal => _weight * _serviceType.basePricePerKg;
  double get _total => _subtotal - _discount;

  Future<void> _applyPromo() async {
    if (_promoController.text.isEmpty) return;
    final promoProvider = context.read<PromoProvider>();
    final success = await promoProvider.applyPromoCode(_promoController.text, _subtotal);
    if (success && promoProvider.appliedPromo != null) {
      setState(() {
        _discount = promoProvider.appliedPromo!.calculateDiscount(_subtotal);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Promo applied!'), backgroundColor: AppColors.success),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid promo code'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid weight'), backgroundColor: AppColors.error),
      );
      return;
    }

    final userProvider = context.read<UserProvider>();
    final orderProvider = context.read<OrderProvider>();

await orderProvider.createOrder(
      customerId: userProvider.user!.uid,
      customerName: userProvider.user!.fullName,
      customerPhone: userProvider.user!.phoneNumber,
      serviceType: _serviceType,
      totalWeightKg: _weight,
      soapPreference: _soapPreference,
      promoCode: _promoController.text.isNotEmpty ? _promoController.text : null,
      pickupRequested: _requestPickup,
      pickupScheduledAt: _pickupDate,
      deliveryRequested: _requestDelivery,
      deliveryScheduledAt: _deliveryDate,
      deliveryAddress: _addressController.text.isNotEmpty ? _addressController.text : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (mounted && orderProvider.currentOrder != null) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: 8),
            Text('Order Placed!'),
          ],
        ),
        content: Text('Your order has been placed successfully. You can track its status in the app.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isPickup) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) {
      setState(() {
        if (isPickup) {
          _pickupDate = date;
        } else {
          _deliveryDate = date;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Order'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSection(
                title: 'Laundry Details',
                children: [
                  CustomTextField(
                    controller: _weightController,
                    label: 'Laundry Weight (kg)',
                    prefixIcon: Icon(Icons.scale),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please enter weight';
                      final weight = double.tryParse(value);
                      if (weight == null || weight <= 0) return 'Invalid weight';
                      return null;
                    },
                    helperText: 'Max ${Environment.maxMachineCapacityKg}kg per load',
                  ),
                  if (_weight > 0) ...[
                    const SizedBox(height: 8),
                    Text('$_loads load(s) required', style: AppTextStyles.bodySmall),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Service Type',
                children: [
                  _buildServiceTypeCard(ServiceType.washOnly, 'Wash Only', '${Environment.basePricePerKg} PHP/kg'),
                  _buildServiceTypeCard(ServiceType.dryOnly, 'Dry Only', '${Environment.dryingPricePerKg} PHP/kg'),
                  _buildServiceTypeCard(ServiceType.washAndDry, 'Wash & Dry', '${Environment.basePricePerKg + Environment.dryingPricePerKg} PHP/kg'),
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Detergent',
                children: [
                  _buildSoapOption(SoapPreference.shopProvided, 'Shop Provided'),
                  _buildSoapOption(SoapPreference.customerProvided, 'Customer Provided'),
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Pickup & Delivery',
                children: [
                  SwitchListTile(
                    title: const Text('Request Pickup'),
                    value: _requestPickup,
                    onChanged: (value) => setState(() {
                      _requestPickup = value;
                      if (value) _selectDate(true);
                    }),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_pickupDate != null)
                    Text('Pickup: ${_pickupDate!.day}/${_pickupDate!.month}/${_pickupDate!.year}'),
                  SwitchListTile(
                    title: const Text('Request Delivery'),
                    value: _requestDelivery,
                    onChanged: (value) => setState(() {
                      _requestDelivery = value;
                      if (value) _selectDate(false);
                    }),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_deliveryDate != null)
                    Text('Delivery: ${_deliveryDate!.day}/${_deliveryDate!.month}/${_deliveryDate!.year}'),
                  if (_requestDelivery) ...[
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _addressController,
                      label: 'Delivery Address',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Promo Code',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _promoController,
                          label: 'Code',
                          prefixIcon: Icon(Icons.card_giftcard),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CustomButton(text: 'Apply', onPressed: _applyPromo),
                    ],
                  ),
                  if (_discount > 0) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.check, color: AppColors.success),
                          const SizedBox(width: 8),
                          Text('-${_discount.toStringAsFixed(2)} PHP discount'),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: 'Notes (Optional)',
                children: [
                  CustomTextField(
                    controller: _notesController,
                    label: 'Special Instructions',
                    prefixIcon: Icon(Icons.note),
                    maxLines: 3,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildPriceSummary(),
              const SizedBox(height: 16),
              Consumer<OrderProvider>(
                builder: (context, provider, _) {
                  return CustomButton(
                    text: provider.isLoading ? 'Placing Order...' : 'Place Order (${_total.toStringAsFixed(2)} PHP)',
                    onPressed: provider.isLoading ? null : _placeOrder,
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.headlineSmall),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildServiceTypeCard(ServiceType type, String label, String price) {
    final selected = _serviceType == type;
    return InkWell(
      onTap: () => setState(() => _serviceType = type),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _serviceType == type ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.bodyLarge),
                  Text(price, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoapOption(SoapPreference pref, String label) {
    final selected = _soapPreference == pref;
    return InkWell(
      onTap: () => setState(() => _soapPreference = pref),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _soapPreference == pref ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Text(label, style: AppTextStyles.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          _buildPriceRow('Subtotal', _subtotal),
          if (_discount > 0) _buildPriceRow('Discount', -_discount, isDiscount: true),
          Divider(color: AppColors.divider),
          _buildPriceRow('Total', _total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isDiscount = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)
                : AppTextStyles.bodyMedium,
          ),
          Text(
            isDiscount ? '-${amount.abs().toStringAsFixed(2)} PHP' : '${amount.toStringAsFixed(2)} PHP',
            style: isTotal
                ? AppTextStyles.headlineSmall.copyWith(color: AppColors.primary)
                : (isDiscount ? AppTextStyles.bodyMedium.copyWith(color: AppColors.success) : AppTextStyles.bodyMedium),
          ),
        ],
      ),
    );
  }
}
