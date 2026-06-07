import 'package:flutter/material.dart';
import 'package:laundry_app/models/machine_model.dart';
import 'package:laundry_app/services/database_service.dart';

class MachineProvider extends ChangeNotifier {
  final DatabaseService _dbService;

  MachineProvider({required DatabaseService dbService}) : _dbService = dbService;

  List<MachineModel> _machines = [];
  bool _isLoading = false;
  String? _error;

  List<MachineModel> get machines => _machines;
  List<MachineModel> get availableMachines => _machines.where((m) => m.isAvailable).toList();
  List<MachineModel> get inUseMachines => _machines.where((m) => m.isInUse).toList();
  List<MachineModel> get maintenanceMachines => _machines.where((m) => m.isUnderMaintenance).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  void listenToMachines() {
    _dbService.streamMachines().listen((machines) {
      _machines = machines;
      notifyListeners();
    });
  }

  Future<void> loadMachines() async {
    _setLoading(true);
    try {
      // Initial load via stream
      listenToMachines();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  MachineModel? getMachineById(String machineId) {
    try {
      return _machines.firstWhere((m) => m.machineId == machineId);
    } catch (e) {
      return null;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
