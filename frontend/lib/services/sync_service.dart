import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:task_management_app/services/local_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:task_management_app/utils/constants.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  StreamSubscription? _connectivitySubscription;
  bool _isSyncing = false;

  void init() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.isNotEmpty && results.first != ConnectivityResult.none) {
        syncData();
      }
    });
  }

  Future<void> syncData() async {
    if (_isSyncing) return;
    
    final pendingItems = LocalStorage.getPendingSyncItems();
    if (pendingItems.isEmpty) return;

    _isSyncing = true;
    debugPrint("Syncing ${pendingItems.length} items...");

    try {
      for (var item in pendingItems) {
        // Simple logic: send each item back to API
        // In a real app, this would be more complex and handle different entity types
        final success = await _pushToServer(item);
        if (success) {
          // Remove from queue or mark as synced
        }
      }
      
      await LocalStorage.clearSyncQueue();
      debugPrint("Sync completed successfully.");
    } catch (e) {
      debugPrint("Sync failed: $e");
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> _pushToServer(Map<String, dynamic> item) async {
    try {
      final token = await const FlutterSecureStorage().read(key: 'token');
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.post(
        Uri.parse('${AppConstants.tasksUrl}/sync'),
        body: json.encode(item),
        headers: headers
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Sync push error: $e');
      return false;
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }
}
