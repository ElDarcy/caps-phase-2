import 'package:flutter/material.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Overview', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 12),
            _buildStatRow(),
            const SizedBox(height: 24),
            Text('Quick Actions', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 12),
            _buildActionRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow() {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Active Orders', '0', Icons.hourglass_empty, AppColors.warning)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Completed', '0', Icons.check_circle_outline, AppColors.success)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              Text(value, style: AppTextStyles.headlineSmall.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildActionCard('Manage Orders', Icons.list_alt),
        _buildActionCard('Reports', Icons.analytics),
        _buildActionCard('Promos', Icons.local_offer),
        _buildActionCard('Users', Icons.people),
      ],
    );
  }

  Widget _buildActionCard(String label, IconData icon) {
    return Container(
      width: (MediaQuery.of(context).size.width - 44) / 2,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(label, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
