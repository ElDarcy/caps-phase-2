import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/models/order_model.dart';
import 'package:laundry_app/providers/order_provider.dart';
import 'package:laundry_app/providers/user_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<UserProvider>().user?.uid ?? '';
      context.read<OrderProvider>().loadCustomerOrders(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          if (provider.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  Text('No orders yet', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.orders.length,
            itemBuilder: (context, index) {
              final order = provider.orders[index];
              return _buildOrderCard(order);
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order #${order.orderId.substring(0, 8)}', style: AppTextStyles.headlineSmall),
              _buildStatusBadge(order.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(order.serviceType.label, style: AppTextStyles.bodyMedium),
          Text('${order.totalWeightKg}kg • ${order.totalLoads} load(s)', style: AppTextStyles.bodySmall),
          const Divider(height: 24),
          _buildProgressSteps(order.status),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.completed:
        color = AppColors.success;
        break;
      case OrderStatus.cancelled:
        color = AppColors.error;
        break;
      case OrderStatus.washing:
      case OrderStatus.drying:
      case OrderStatus.folding:
      case OrderStatus.delivering:
        color = AppColors.warning;
        break;
      default:
        color = AppColors.info;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(status.label, style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildProgressSteps(OrderStatus currentStatus) {
    final steps = [
      (OrderStatus.received, 'Received'),
      (OrderStatus.washing, 'Washing'),
      (OrderStatus.drying, 'Drying'),
      (OrderStatus.folding, 'Folding'),
      (OrderStatus.readyForDelivery, 'Ready'),
      (OrderStatus.completed, 'Completed'),
    ];
    final currentIndex = steps.indexWhere((s) => s.$1 == currentStatus);
    
    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isComplete = index < currentIndex;
        final isCurrent = index == currentIndex;
        return Row(
          children: [
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: isComplete || isCurrent ? AppColors.primary : AppColors.divider,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isComplete ? Icons.check : Icons.circle,
                size: 14,
                color: isComplete || isCurrent ? Colors.white : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              step.$2,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isCurrent ? AppColors.primary : (isComplete ? AppColors.textSecondary : AppColors.textMuted),
                fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        );
      }),
    );
  }
}
