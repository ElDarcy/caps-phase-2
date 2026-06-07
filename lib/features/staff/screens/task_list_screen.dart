import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/models/order_model.dart';
import 'package:laundry_app/providers/order_provider.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
@override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Staff view all orders - simplified without provider for now
    });
  }

  @override
  Widget build(BuildContext context) {
    // Simplified for staff - shows sample data for now
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Tasks'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: AppColors.success),
            const SizedBox(height: 16),
            Text('No pending tasks', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 8),
            Text('All laundry has been processed', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(OrderModel order, OrderProvider provider) {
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
          Text(order.customerName, style: AppTextStyles.bodyMedium),
          Text('${order.serviceType.label} • ${order.totalWeightKg}kg', style: AppTextStyles.bodySmall),
          const Divider(height: 24),
          _buildActionButtons(order, provider),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.received: color = AppColors.info; break;
      case OrderStatus.washing: color = AppColors.warning; break;
      case OrderStatus.drying: color = AppColors.secondary; break;
      case OrderStatus.folding: color = AppColors.primary; break;
      case OrderStatus.readyForDelivery: color = AppColors.success; break;
      default: color = AppColors.textMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(status.label, style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildActionButtons(OrderModel order, OrderProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (order.status == OrderStatus.received)
          ElevatedButton(
            onPressed: () => provider.updateOrderStatus(order.orderId, OrderStatus.washing),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Start Washing'),
          ),
        if (order.status == OrderStatus.washing)
          ElevatedButton(
            onPressed: () => provider.updateOrderStatus(order.orderId, OrderStatus.drying),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
            child: const Text('Start Drying'),
          ),
        if (order.status == OrderStatus.drying)
          ElevatedButton(
            onPressed: () => provider.updateOrderStatus(order.orderId, OrderStatus.folding),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Start Folding'),
          ),
        if (order.status == OrderStatus.folding)
          ElevatedButton(
            onPressed: () => provider.updateOrderStatus(order.orderId, OrderStatus.readyForDelivery),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Mark Ready'),
          ),
      ],
    );
  }
}
