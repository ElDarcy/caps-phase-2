import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/models/machine_model.dart';
import 'package:laundry_app/providers/machine_provider.dart';
import 'package:laundry_app/config/environment.dart';

class MachineAvailabilityScreen extends StatefulWidget {
  const MachineAvailabilityScreen({super.key});

  @override
  State<MachineAvailabilityScreen> createState() => _MachineAvailabilityScreenState();
}

class _MachineAvailabilityScreenState extends State<MachineAvailabilityScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MachineProvider>().loadMachines();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Machine Availability'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Washers'),
            Tab(text: 'Dryers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMachineList(MachineType.washer),
          _buildMachineList(MachineType.dryer),
        ],
      ),
    );
  }

  Widget _buildMachineList(MachineType type) {
    return Consumer<MachineProvider>(
      builder: (context, provider, _) {
        final machines = provider.machines.where((m) => m.type == type).toList();
        if (machines.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, size: 64, color: AppColors.textMuted),
                const SizedBox(height: 16),
                Text('No ${type.value}s available', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: machines.length,
          itemBuilder: (context, index) {
            return _buildMachineCard(machines[index]);
          },
        );
      },
    );
  }

  Widget _buildMachineCard(MachineModel machine) {
    final isAvailable = machine.status == MachineStatus.available;
    final isInUse = machine.status == MachineStatus.inUse;
    final isMaintenance = machine.status == MachineStatus.maintenance;
    
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    if (isAvailable) {
      statusColor = AppColors.machineAvailable;
      statusText = 'Available';
      statusIcon = Icons.check_circle;
    } else if (isInUse) {
      statusColor = AppColors.machineInUse;
      statusText = 'In Use';
      statusIcon = Icons.play_circle;
    } else if (isMaintenance) {
      statusColor = AppColors.machineMaintenance;
      statusText = 'Under Maintenance';
      statusIcon = Icons.build;
    } else {
      statusColor = AppColors.textMuted;
      statusText = 'Offline';
      statusIcon = Icons.power_off;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              machine.type == MachineType.washer ? Icons.local_laundry_service : Icons.dry_cleaning,
              color: statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(machine.name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Capacity: ${machine.capacityKg}kg', style: AppTextStyles.bodySmall),
                if (isInUse && machine.remainingCycleMinutes != null) ...[
                  const SizedBox(height: 4),
                  Text('${machine.remainingCycleMinutes} min remaining', style: AppTextStyles.caption.copyWith(color: statusColor)),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 14, color: statusColor),
                const SizedBox(width: 4),
                Text(statusText, style: AppTextStyles.caption.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
