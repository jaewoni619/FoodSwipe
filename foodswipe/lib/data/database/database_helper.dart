import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';

/// Platform-aware database helper that provides a no-op implementation for web
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  
  // Private constructor for singleton pattern
  DatabaseHelper._internal();
  
  // Factory constructor returns the singleton instance
  factory DatabaseHelper() => _instance;
  
  // In-memory storage for web platform
  List<MenuItem> _webStorage = [];
  
  /// Mock database getter for compatibility
  Future<dynamic> get database async {
    if (kIsWeb) {
      return _webStorage;
    }
    throw UnsupportedError('Database is only supported on mobile platforms');
  }
  
  /// Inserts a list of menu items
  Future<void> insertMenuItems(List<MenuItem> items) async {
    if (kIsWeb) {
      _webStorage = List.from(items);
      return;
    }
    throw UnsupportedError('Database operations are only supported on mobile platforms');
  }
  
  /// Retrieves all menu items
  Future<List<MenuItem>> getMenuItems() async {
    if (kIsWeb) {
      return List.from(_webStorage);
    }
    throw UnsupportedError('Database operations are only supported on mobile platforms');
  }
  
  /// Clears all menu items
  Future<void> clearMenuItems() async {
    if (kIsWeb) {
      _webStorage.clear();
      return;
    }
    throw UnsupportedError('Database operations are only supported on mobile platforms');
  }
  
  /// Closes the database (no-op for web)
  Future<void> close() async {
    // No-op for web
  }
}