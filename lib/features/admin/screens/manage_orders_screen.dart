import 'package:flutter/material.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';

class ManageOrdersScreen extends StatelessWidget {
  const ManageOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Orders'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Center(child: Text('Manage Orders - Coming Soon', style: AppTextStyles.bodyLarge)),
    );
  }
}
