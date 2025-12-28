import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'queue_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SafeQueue Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () async {
              await authService.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF8FAFF), Color(0xFFE3F0FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user, size: 80, color: Colors.blue.shade700),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome,',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    user?.displayName ?? user?.email ?? 'User',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'You are now signed in to SafeQueue!',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 40),
                  // Service Center Options
                  Text('Choose a Service Center:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  _serviceButton(context, 1, 'Home Affairs - Main Branch'),
                  const SizedBox(height: 12),
                  _serviceButton(context, 2, 'SARS - Central Office'),
                  const SizedBox(height: 12),
                  _serviceButton(context, 3, 'License Department'),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign Out'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      await authService.signOut();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),
                  // My Appointments Section
                  const SizedBox(height: 32),
                  Text('My Appointments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _appointmentsList(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _serviceButton(BuildContext context, int branchId, String branchName) {
    return SizedBox(
      width: 320,
      height: 56,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.queue),
        label: Text(branchName),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 6,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => QueueScreen(
                branchId: branchId,
                branchName: branchName,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _appointmentsList(BuildContext context) {
    final mockAppointments = [
      {
        'branch': 'Home Affairs - Main Branch',
        'time': '10:30 AM',
        'status': 'Upcoming',
        'location': '123 Main St, Pretoria',
        'mapsUrl': 'https://www.google.com/maps/search/?api=1&query=123+Main+St+Pretoria',
        'parking': 'Available',
        'service': 'Renew ID',
      },
      {
        'branch': 'SARS - Central Office',
        'time': '11:00 AM',
        'status': 'Upcoming',
        'location': '456 Tax Ave, Johannesburg',
        'mapsUrl': 'https://www.google.com/maps/search/?api=1&query=456+Tax+Ave+Johannesburg',
        'parking': 'Limited',
        'service': 'Tax Consultation',
      },
      {
        'branch': 'License Department',
        'time': '12:00 PM',
        'status': 'Completed',
        'location': '789 License Rd, Cape Town',
        'mapsUrl': 'https://www.google.com/maps/search/?api=1&query=789+License+Rd+Cape+Town',
        'parking': 'Available',
        'service': 'Renew License',
      },
    ];
    return Column(
      children: mockAppointments.map((appt) => Card(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 24),
        child: ListTile(
          leading: Icon(
            appt['status'] == 'Upcoming' ? Icons.event_available : Icons.event,
            color: appt['status'] == 'Upcoming' ? Colors.green : Colors.grey,
          ),
          title: Text(appt['branch'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Time: ${appt['time'] ?? ''}\nService: ${appt['service'] ?? ''}'),
          trailing: Text(appt['status'] ?? '', style: TextStyle(
            color: appt['status'] == 'Upcoming' ? Colors.green : Colors.grey,
            fontWeight: FontWeight.w600,
          )),
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('Appointment at ${appt['branch'] ?? ''}'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Time: ${appt['time'] ?? ''}'),
                    Text('Service: ${appt['service'] ?? ''}'),
                    Text('Location: ${appt['location'] ?? ''}'),
                    Text('Parking: ${appt['parking'] ?? ''}'),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.map),
                      label: const Text('Open in Google Maps'),
                      onPressed: () {
                        Navigator.pop(context);
                        // Launch Google Maps URL
                        // Use url_launcher in a real app
                      },
                    ),
                  ],
                ),
                actions: [
                  if (appt['status'] == 'Upcoming')
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel Appointment'),
                    ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
      )).toList(),
    );
  }
}
