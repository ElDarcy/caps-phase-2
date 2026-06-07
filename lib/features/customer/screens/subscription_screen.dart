import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/core/widgets/custom_button.dart';
import 'package:laundry_app/models/loyalty_model.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  SubscriptionTier _selectedTier = SubscriptionTier.none;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription Plans'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Choose a Plan', style: AppTextStyles.headlineLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Get exclusive benefits with our subscription plans', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            _buildPlanCard(SubscriptionTier.basic, 'Basic Plan', '499/month', ['10% discount on all orders', 'Priority scheduling', 'Free pickup on orders over 5kg']),
            const SizedBox(height: 16),
            _buildPlanCard(SubscriptionTier.premium, 'Premium Plan', '999/month', ['20% discount on all orders', 'Unlimited free pickup', 'Unlimited free delivery', 'Priority support', 'Exclusive promos']),
            const SizedBox(height: 32),
            _buildCurrentPlanInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(SubscriptionTier tier, String name, String price, List<String> benefits) {
    final isSelected = _selectedTier == tier;
    return InkWell(
      onTap: () => setState(() => _selectedTier = tier),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.divider, width: isSelected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: AppTextStyles.headlineSmall.copyWith(color: isSelected ? AppColors.primary : null)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                  child: Text(price, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...benefits.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [Icon(Icons.check, size: 18, color: AppColors.success), const SizedBox(width: 8), Text(b)]),
            )),
            const SizedBox(height: 12),
            CustomButton(text: isSelected ? 'Selected' : 'Select Plan', onPressed: isSelected ? null : () => _showSubscribeDialog(name)),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPlanInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current Plan', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.card_membership, color: AppColors.primary, size: 32),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Basic Plan', style: AppTextStyles.bodyLarge),
                Text('Expires: Dec 31, 2024', style: AppTextStyles.bodySmall),
              ],
            ),
          ]),
        ],
      ),
    );
  }

  void _showSubscribeDialog(String planName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Subscribe to $planName'),
        content: Text('Are you sure you want to subscribe to $planName?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Subscribed to $planName!')));
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
