import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../firebase_options.dart';
import 'screens/queue_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SafeQueueApp());
}

class SafeQueueApp extends StatelessWidget {
  const SafeQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthService(),
      child: Consumer<AuthService>(
        builder: (context, authService, _) {
          return MaterialApp(
            title: 'SafeQueue',
            theme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
              fontFamily: 'Poppins',
              scaffoldBackgroundColor: Colors.transparent,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Colors.white,
              ),
              cardTheme: CardThemeData(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 8,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 6,
                  textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            home: authService.isAuthenticated ? const HomeScreen() : const LoginScreen(),
          );
        },
      ),
    );
  }
}

class BranchSelectionScreen extends StatelessWidget {
  const BranchSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SafeQueue'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select a Service Center',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildBranchCard(
              context,
              'Home Affairs - Main Branch',
              'Currently serving: 45',
              '12 people in queue',
              () => _navigateToQueue(context, 1, 'Home Affairs - Main Branch'),
            ),
            const SizedBox(height: 12),
            _buildBranchCard(
              context,
              'Post Office - Central',
              'Currently serving: 23',
              '8 people in queue',
              () => _navigateToQueue(context, 2, 'Post Office - Central'),
            ),
            const SizedBox(height: 12),
            _buildBranchCard(
              context,
              'Bank - Downtown',
              'Currently serving: 67',
              '15 people in queue',
              () => _navigateToQueue(context, 3, 'Bank - Downtown'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchCard(
    BuildContext context,
    String name,
    String currentServing,
    String queueLength,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(currentServing),
            Text(queueLength),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  void _navigateToQueue(BuildContext context, int branchId, String branchName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QueueScreen(
          branchId: branchId,
          branchName: branchName,
        ),
      ),
    );
  }
}
