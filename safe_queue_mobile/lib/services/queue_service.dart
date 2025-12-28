import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../data/local/database_helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QueueService {
  static String get baseUrl {
    if (Platform.isAndroid) return 'http://10.0.2.2:8080/api';
    return 'http://localhost:8080/api';
  }

  static String get authHeader {
    String credentials = "user:1b7f793e-7592-4753-918d-0cf1746e8452";
    return 'Basic ${base64Encode(utf8.encode(credentials))}';
  }
  
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Join a queue at a specific branch (mocked for UI testing)
  Future<Map<String, dynamic>?> joinQueue(int branchId, String userId, {String service = 'General', String time = ''}) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    final mockTicketNumber = DateTime.now().millisecondsSinceEpoch % 1000;
    String branchName;
    switch (branchId) {
      case 1:
        branchName = 'Home Affairs - Main Branch';
        break;
      case 2:
        branchName = 'SARS - Central Office';
        break;
      case 3:
        branchName = 'License Department';
        break;
      default:
        branchName = 'Unknown';
    }
    final data = {
      'ticketNumber': mockTicketNumber,
      'branchName': branchName,
      'service': service,
      'time': time,
    };
    await _dbHelper.saveTicket({
      'ticketId': '${branchId}_$mockTicketNumber',
      'centreName': data['branchName'],
      'tokenNumber': data['ticketNumber'],
      'status': 'waiting',
      'timestamp': DateTime.now().toIso8601String(),
      'service': service,
      'time': time,
    });
    // Store ticket in Firestore
    await _firestore.collection('tickets').add({
      'ticketId': '${branchId}_$mockTicketNumber',
      'userId': userId,
      'centreName': data['branchName'],
      'tokenNumber': data['ticketNumber'],
      'status': 'waiting',
      'timestamp': DateTime.now().toIso8601String(),
      'service': service,
      'time': time,
    });
    return data;
  }

  // Get current queue status (mock data for now)
  Future<Map<String, dynamic>?> getQueueStatus(int branchId) async {
    // Return mock data for different branches
    switch (branchId) {
      case 1:
        return {
          'currentServing': 45,
          'lastIssued': 52,
          'appointmentTime': '10:30 AM',
          'branchName': 'Home Affairs - Main Branch',
        };
      case 2:
        return {
          'currentServing': 12,
          'lastIssued': 18,
          'appointmentTime': '11:00 AM',
          'branchName': 'SARS - Central Office',
        };
      case 3:
        return {
          'currentServing': 8,
          'lastIssued': 15,
          'appointmentTime': '12:00 PM',
          'branchName': 'License Department',
        };
      default:
        return {
          'currentServing': 0,
          'lastIssued': 0,
          'appointmentTime': 'N/A',
          'branchName': 'Unknown',
        };
    }
  }

  // Get active ticket from local storage
  Future<Map<String, dynamic>?> getActiveTicket() async {
    return await _dbHelper.getActiveTicket();
  }

  // Delete a ticket by ticketId
  Future<void> deleteTicket(String ticketId) async {
    await _dbHelper.deleteTicket(ticketId);
  }
}