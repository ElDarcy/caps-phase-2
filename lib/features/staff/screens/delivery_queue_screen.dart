import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/models/delivery_model.dart';
import 'package:laundry_app/providers/delivery_provider.dart';

class DeliveryQueueScreen extends StatefulWidget {
  const DeliveryQueueScreen({super.key});

  @override
  State<DeliveryQueueScreen> createState() => _DeliveryQueueScreenState();
}

class _DeliveryQueueScreenState extends State<DeliveryQueueScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeliveryProvider>().loadDeliveries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Queue'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<DeliveryProvider>(
        builder: (context, provider, _) {
          final deliveries = provider.deliveries;
          if (deliveries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_shipping, size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  Text('No deliveries scheduled', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: deliveries.length,
            itemBuilder: (context, index) {
              return _buildDeliveryCard(deliveries[index], provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildDeliveryCard(DeliveryModel delivery, DeliveryProvider provider) {
    final isPickup = delivery.type == DeliveryType.pickup;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (isPickup ? AppColors.primary : AppColors.secondary).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(isPickup ? Icons.delivery_dining : Icons.home, color: isPickup ? AppColors.primary : AppColors.secondary),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(delivery.isHighPriority ? 'HIGH PRIORITY' : 'Normal', style: AppTextStyles.caption.copyWith(color: delivery.isHighPriority ? AppColors.error : AppColors.textMuted)),
                      Text('#${delivery.queuePosition}', style: AppTextStyles.bodyLarge),
                    ],
                  ),
                ],
              ),
              _buildStatusBadge(delivery.status),
            ],
          ),
          const Divider(height: 16),
          Text(delivery.customerName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          Text(delivery.address, style: AppTextStyles.bodySmall),
          Text('Scheduled: ${delivery.scheduledAt.day}/${delivery.scheduledAt.month}/${delivery.scheduledAt.year}', style: AppTextStyles.caption),
          if (delivery.status == DeliveryStatus.scheduled)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ElevatedButton(
                onPressed: () => provider.updateDeliveryStatus(delivery.deliveryId, DeliveryStatus.inProgress),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                child: const Text('Start Delivery'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(DeliveryStatus status) {
    Color color;
    String label;
    switch (status) {
      case DeliveryStatus.scheduled: color = AppColors.info; label = 'Scheduled'; break;
      case DeliveryStatus.inProgress: color = AppColors.warning; label = 'In Progress'; break;
      case DeliveryStatus.completed: color = AppColors.success; label = 'Completed'; break;
      default: color = AppColors.error; label = 'Cancelled';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
