import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:laundry_app/core/constants/app_colors.dart';
import 'package:laundry_app/core/constants/app_text_styles.dart';
import 'package:laundry_app/models/machine_model.dart';
import 'package:laundry_app/providers/machine_provider.dart';

class MachineMonitorScreen extends StatefulWidget {
  const MachineMonitorScreen({super.key});

  @override
  State<MachineMonitorScreen> createState() => _MachineMonitorScreenState();
}

class _MachineMonitorScreenState extends State<MachineMonitorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MachineProvider>().loadMachines();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Machine Monitor'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<MachineProvider>(
        builder: (context, provider, _) {
          final machines = provider.machines;
          if (machines.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  Text('No machines found', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textMuted)),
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
      ),
    );
  }

  Widget _buildMachineCard(MachineModel machine) {
    Color statusColor;
    String statusText;
    
    switch (machine.status) {
      case MachineStatus.available:
        statusColor = AppColors.machineAvailable;
        statusText = 'Available';
        break;
      case MachineStatus.inUse:
        statusColor = AppColors.machineInUse;
        statusText = 'In Use';
        break;
      case MachineStatus.maintenance:
        statusColor = AppColors.machineMaintenance;
        statusText = 'Maintenance';
        break;
      default:
        statusColor = AppColors.textMuted;
        statusText = 'Offline';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(machine.type == MachineType.washer ? Icons.local_laundry_service : Icons.dry_cleaning, color: statusColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(machine.name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                Text('Capacity: ${machine.capacityKg}kg', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(statusText, style: AppTextStyles.caption.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
