import 'package:flutter/material.dart';
import '../services/queue_service.dart';

class QueueScreen extends StatefulWidget {
  final int branchId;
  final String branchName;

  const QueueScreen({
    super.key,
    required this.branchId,
    required this.branchName,
  });

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  final QueueService _queueService = QueueService();
  Map<String, dynamic>? _myTicket;
  Map<String, dynamic>? _queueStatus;
  bool _isLoading = false;
  String _selectedService = '';
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _loadActiveTicket();
    _loadQueueStatus();
  }

  Future<void> _loadActiveTicket() async {
    final ticket = await _queueService.getActiveTicket();
    setState(() {
      _myTicket = ticket;
    });
  }

  Future<void> _loadQueueStatus() async {
    final status = await _queueService.getQueueStatus(widget.branchId);
    setState(() {
      _queueStatus = status;
    });
  }

  Future<void> _joinQueue() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final result = await _queueService.joinQueue(
        widget.branchId,
        'user_${DateTime.now().millisecondsSinceEpoch}',
        service: _selectedService,
        time: _selectedTime?.format(context) ?? '',
      );
      setState(() {
        _isLoading = false;
      });
      if (result != null) {
        setState(() {
          _myTicket = {
            'ticketNumber': result['ticketNumber'],
            'branchName': result['branchName'],
            'service': result['service'],
            'time': result['time'],
            'status': 'waiting',
          };
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ticket issued for $_selectedService at ${_selectedTime?.format(context) ?? ''}! Your number: ${result['ticketNumber']}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to get ticket. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _serviceDropdown() {
    List<String> services;
    switch (widget.branchId) {
      case 1:
        services = ['Renew ID', 'Create New ID', 'Get New Passport'];
        break;
      case 2:
        services = ['Tax Consultation', 'File Tax Return', 'Get Tax Certificate'];
        break;
      case 3:
        services = ['Renew License', 'New License Application', 'Replace Lost License'];
        break;
      default:
        services = ['General'];
    }
    if (_selectedService.isEmpty) _selectedService = services.first;
    return DropdownButtonFormField<String>(
      value: _selectedService,
      items: services.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (val) {
        setState(() {
          _selectedService = val ?? services.first;
        });
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  // Office hours for each branch (mocked)
  Map<int, List<TimeOfDay>> getOfficeHours(int branchId) {
    // 8:00 to 16:00, every 30 minutes
    List<TimeOfDay> slots = List.generate(17, (i) => TimeOfDay(hour: 8 + (i ~/ 2), minute: (i % 2) * 30));
    return {branchId: slots};
  }

  // Mocked booked times for demonstration
  List<TimeOfDay> getBookedTimes(int branchId) {
    // Pretend 10:00 and 14:30 are booked
    return [TimeOfDay(hour: 10, minute: 0), TimeOfDay(hour: 14, minute: 30)];
  }

  Widget _availabilityWidget() {
    final officeHours = getOfficeHours(widget.branchId)[widget.branchId]!;
    final booked = getBookedTimes(widget.branchId);
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Availability', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: officeHours.map((slot) {
                final isBooked = booked.any((b) => b.hour == slot.hour && b.minute == slot.minute);
                final isSelected = _selectedTime != null && _selectedTime!.hour == slot.hour && _selectedTime!.minute == slot.minute;
                return ChoiceChip(
                  label: Text(slot.format(context)),
                  selected: isSelected,
                  onSelected: isBooked
                      ? null
                      : (selected) {
                          setState(() {
                            _selectedTime = slot;
                          });
                        },
                  selectedColor: Colors.blue.shade700,
                  backgroundColor: isBooked ? Colors.grey.shade300 : Colors.grey.shade100,
                  labelStyle: TextStyle(
                    color: isBooked ? Colors.grey : (isSelected ? Colors.white : Colors.black),
                  ),
                );
              }).toList(),
            ),
            if (_selectedTime != null && !officeHours.any((slot) => slot.hour == _selectedTime!.hour && slot.minute == _selectedTime!.minute))
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Selected time is outside office hours.', style: TextStyle(color: Colors.red.shade700)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentServing = _queueStatus?['currentServing'] ?? 0;
    final lastIssued = _queueStatus?['lastIssued'] ?? 0;
    final appointmentTime = _queueStatus?['appointmentTime'] ?? 'N/A';
    final branchName = _queueStatus?['branchName'] ?? widget.branchName;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.branchName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade700, Colors.cyan.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade700, Colors.cyan.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Current Queue Status
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 8,
                    color: Colors.white.withOpacity(0.95),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text(
                            branchName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Now Serving',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.blueGrey.shade700,
                            ),
                          ),
                          Text(
                            '$currentServing',
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Colors.green.shade600,
                              fontWeight: FontWeight.bold,
                              shadows: [Shadow(blurRadius: 10, color: Colors.green.shade100, offset: Offset(0, 4))],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Last Issued: $lastIssued', style: TextStyle(color: Colors.grey.shade700)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time, size: 20, color: Colors.blueGrey),
                              const SizedBox(width: 6),
                              Text('Appointment: $appointmentTime', style: TextStyle(color: Colors.blueGrey.shade700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // My Ticket Status
                  if (_myTicket != null) ...[
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 8,
                      color: Colors.blue.shade50.withOpacity(0.95),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Text(
                              'Your Number',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_myTicket!['ticketNumber'] ?? _myTicket!['tokenNumber']}',
                              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                                shadows: [Shadow(blurRadius: 10, color: Colors.blue.shade100, offset: Offset(0, 4))],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getWaitingMessage(currentServing, _myTicket!['ticketNumber'] ?? _myTicket!['tokenNumber']),
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.blueGrey.shade700),
                            ),
                            const SizedBox(height: 8),
                            if (_myTicket!['service'] != null)
                              Text('Service: ${_myTicket!['service']}', style: TextStyle(color: Colors.blueGrey.shade700)),
                            if (_myTicket!['time'] != null)
                              Text('Time: ${_myTicket!['time']}', style: TextStyle(color: Colors.blueGrey.shade700)),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('Cancel Appointment'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade400,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                await QueueService().deleteTicket(_myTicket!['ticketId'] ?? '');
                                await _loadActiveTicket();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Appointment cancelled.')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // Service selection for queue booking
                    Text('Select Service:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                    const SizedBox(height: 12),
                    _serviceDropdown(),
                    const SizedBox(height: 16),
                    // Time selection for ticket
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.access_time),
                            label: Text(_selectedTime == null ? 'Select Time' : _selectedTime!.format(context)),
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (picked != null) setState(() => _selectedTime = picked);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Availability screen (mocked)
                    _availabilityWidget(),
                    const SizedBox(height: 16),
                    // Join Queue Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: (_isLoading || _selectedTime == null) ? null : _joinQueue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 6,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.queue, size: 26),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Get Ticket',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                  SizedBox(height: 24),
                  // Add a fallback if no ticket and no queue status
                  if (_myTicket == null && _queueStatus == null)
                    Center(
                      child: Text(
                        'No queue data available. Please select a service and join the queue.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getWaitingMessage(int currentServing, int myNumber) {
    final peopleAhead = myNumber - currentServing;
    if (peopleAhead <= 0) {
      return 'Your turn is now!';
    } else if (peopleAhead == 1) {
      return 'You\'re next!';
    } else {
      return '$peopleAhead people ahead of you';
    }
  }
}

// Add this widget to the file:
class _AppointmentBookingWidget extends StatefulWidget {
  final int branchId;
  final String branchName;
  final void Function(Map<String, dynamic> appointment) onBooked;
  const _AppointmentBookingWidget({required this.branchId, required this.branchName, required this.onBooked});

  @override
  State<_AppointmentBookingWidget> createState() => _AppointmentBookingWidgetState();
}

class _AppointmentBookingWidgetState extends State<_AppointmentBookingWidget> {
  String? _selectedService;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  List<String> get _services {
    switch (widget.branchId) {
      case 1:
        return ['Renew ID', 'Create New ID', 'Get New Passport'];
      case 2:
        return ['Tax Consultation', 'File Tax Return', 'Get Tax Certificate'];
      case 3:
        return ['Renew License', 'New License Application', 'Replace Lost License'];
      default:
        return ['General'];
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedService = _services.first;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Book an Appointment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedService,
              items: _services.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => _selectedService = val),
              decoration: const InputDecoration(labelText: 'Service'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_selectedDate == null ? 'Select Date' : '${_selectedDate!.toLocal()}'.split(' ')[0]),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.access_time),
                    label: Text(_selectedTime == null ? 'Select Time' : _selectedTime!.format(context)),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) setState(() => _selectedTime = picked);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_selectedDate != null && _selectedTime != null)
                    ? () {
                        widget.onBooked({
                          'branch': widget.branchName,
                          'service': _selectedService,
                          'time': '${_selectedDate!.toLocal()}'.split(' ')[0] + ' ' + (_selectedTime?.format(context) ?? ''),
                        });
                        setState(() {
                          _selectedDate = null;
                          _selectedTime = null;
                        });
                      }
                    : null,
                child: const Text('Book Appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}