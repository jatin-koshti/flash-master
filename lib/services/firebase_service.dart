import 'dart:async';
import 'package:flutter/foundation.dart' hide Category;
import '../models/flashcard.dart';
import '../models/category.dart';

enum SyncStatus { synced, syncing, offline, unconfigured }

class FirebaseSyncService {
  static final FirebaseSyncService _instance = FirebaseSyncService._internal();

  factory FirebaseSyncService() {
    return _instance;
  }

  FirebaseSyncService._internal();

  SyncStatus _status = SyncStatus.synced;
  DateTime? _lastSyncedAt;
  final _statusController = StreamController<SyncStatus>.broadcast();

  SyncStatus get currentStatus => _status;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  Stream<SyncStatus> get statusStream => _statusController.stream;

  /// Simulates or executes cloud sync between SQLite and Firebase Cloud Storage.
  Future<bool> syncData({
    required List<Flashcard> flashcards,
    required List<Category> categories,
  }) async {
    _status = SyncStatus.syncing;
    _statusController.add(_status);

    try {
      // Simulate network request / Firebase Firestore batch write
      await Future.delayed(const Duration(seconds: 2));

      _status = SyncStatus.synced;
      _lastSyncedAt = DateTime.now();
      _statusController.add(_status);
      if (kDebugMode) {
        print('FirebaseSyncService: Successfully synced ${flashcards.length} cards and ${categories.length} categories.');
      }
      return true;
    } catch (e) {
      _status = SyncStatus.offline;
      _statusController.add(_status);
      return false;
    }
  }

  void dispose() {
    _statusController.close();
  }
}
