import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/menu_item.dart';
import '../database/database_helper.dart';

/// Platform-aware storage service that uses SQLite on mobile and SharedPreferences on web
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  DatabaseHelper? _databaseHelper;
  SharedPreferences? _prefs;

  Future<void> init() async {
    if (kIsWeb) {
      _prefs = await SharedPreferences.getInstance();
    } else {
      _databaseHelper = DatabaseHelper();
    }
  }

  /// Save menu items to storage
  Future<void> saveMenuItems(List<MenuItem> items) async {
    if (kIsWeb) {
      final jsonList = items.map((item) => item.toMap()).toList();
      await _prefs?.setString('menu_items', json.encode(jsonList));
    } else {
      await _databaseHelper?.insertMenuItems(items);
    }
  }

  /// Get menu items from storage
  Future<List<MenuItem>> getMenuItems() async {
    if (kIsWeb) {
      final jsonString = _prefs?.getString('menu_items');
      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => MenuItem.fromMap(json)).toList();
      }
      return [];
    } else {
      return await _databaseHelper?.getMenuItems() ?? [];
    }
  }

  /// Clear all menu items
  Future<void> clearMenuItems() async {
    if (kIsWeb) {
      await _prefs?.remove('menu_items');
    } else {
      await _databaseHelper?.clearMenuItems();
    }
  }
}