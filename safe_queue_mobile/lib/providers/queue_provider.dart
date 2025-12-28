import 'package:flutter/material.dart';
import '../services/queue_service.dart';

class QueueProvider extends ChangeNotifier {
  final QueueService _queueService = QueueService();
  Map<String, dynamic>? _myTicket;
  Map<String, dynamic>? _queueStatus;
  bool _isLoading = false;
  TimeOfDay? _selectedTime;
  String _selectedService = '';

  Map<String, dynamic>? get myTicket => _myTicket;
  Map<String, dynamic>? get queueStatus => _queueStatus;
  bool get isLoading => _isLoading;
  TimeOfDay? get selectedTime => _selectedTime;
  String get selectedService => _selectedService;

  void setSelectedService(String service) {
    _selectedService = service;
    notifyListeners();
  }

  void setSelectedTime(TimeOfDay? time) {
    _selectedTime = time;
    notifyListeners();
  }

  Future<void> loadActiveTicket() async {
    _myTicket = await _queueService.getActiveTicket();
    notifyListeners();
  }

  Future<void> loadQueueStatus(int branchId) async {
    _queueStatus = await _queueService.getQueueStatus(branchId);
    notifyListeners();
  }

  Future<void> joinQueue(int branchId, BuildContext context) async {
  _isLoading = true;
  notifyListeners();
  try {
    final result = await _queueService.joinQueue(
      branchId,
      'user_${DateTime.now().millisecondsSinceEpoch}',
      service: _selectedService,
      time: _selectedTime?.format(context) ?? '',
    );
    _isLoading = false;
    if (result != null) {
      _myTicket = {
        'ticketNumber': result['ticketNumber'],
        'branchName': result['branchName'],
        'service': result['service'],
        'time': result['time'],
        'status': 'waiting',
      };
    }
    notifyListeners();
  } catch (e) {
    _isLoading = false;
    notifyListeners();
    rethrow;
  }
}

  void cancelTicket() {
    _myTicket = null;
    notifyListeners();
  }
}
