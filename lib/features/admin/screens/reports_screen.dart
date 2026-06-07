import 'package:flutter/material.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analytics'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sales Report', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 12),
            _buildReportCard('Today\'s Revenue', '₱0'),
            _buildReportCard('Today\'s Orders', '0'),
            _buildReportCard('This Week', '₱0'),
            _buildReportCard('This Month', '₱0'),
            const SizedBox(height: 24),
            Text('Performance', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 12),
            _buildReportCard('Avg. Service Time', '0 min'),
            _buildReportCard('Machine Utilization', '0%'),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(value, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
