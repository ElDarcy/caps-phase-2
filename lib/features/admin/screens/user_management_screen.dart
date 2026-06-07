import 'package:flutter/material.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Center(child: Text('User Management - Coming Soon', style: AppTextStyles.bodyLarge)),
    );
  }
}
