import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/models/promo_model.dart';
import 'package:laundry_app/providers/promo_provider.dart';

class PromoScreen extends StatefulWidget {
  const PromoScreen({super.key});

  @override
  State<PromoScreen> createState() => _PromoScreenState();
}

class _PromoScreenState extends State<PromoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PromoProvider>().loadPromos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Promos & Discounts'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<PromoProvider>(
        builder: (context, provider, _) {
          if (provider.promos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.card_giftcard, size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  Text('No promos available', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.promos.length,
            itemBuilder: (context, index) {
              return _buildPromoCard(provider.promos[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildPromoCard(PromoModel promo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.warning, AppColors.warning.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(promo.code, style: AppTextStyles.headlineMedium.copyWith(color: Colors.white)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  promo.type == PromoType.percentage
                      ? '${promo.discountValue.toInt()}% OFF'
                      : 'PHP ${promo.discountValue.toInt()} OFF',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(promo.description, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.white70),
              const SizedBox(width: 4),
              Text(
                'Valid until ${promo.validUntil.day}/${promo.validUntil.month}/${promo.validUntil.year}',
                style: AppTextStyles.caption.copyWith(color: Colors.white70),
              ),
              if (promo.minOrderAmount != null) ...[
                const SizedBox(width: 16),
                Icon(Icons.shopping_bag, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  'Min ${promo.minOrderAmount!.toInt()} PHP',
                  style: AppTextStyles.caption.copyWith(color: Colors.white70),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
