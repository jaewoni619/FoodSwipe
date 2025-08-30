import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/menu_item.dart';

/// Repository class for managing menu items
/// Handles data fetching from local storage and assets
class MenuRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  /// Fetches menu items from the local storage
  /// If storage is empty, loads from bundled JSON and populates storage
  Future<List<MenuItem>> fetchMenuItems() async {
    try {
      // First, try to get items from the database
      List<MenuItem> items = await _databaseHelper.getMenuItems();
      
      // If database is empty, load from assets
      if (items.isEmpty) {
        items = await _loadFromAssets();
        
        // Save to database for future use
        if (items.isNotEmpty) {
          await _databaseHelper.insertMenuItems(items);
        }
      }
      
      return items;
    } catch (e) {
      throw Exception('Failed to fetch menu items: $e');
    }
  }

  /// Loads menu items from the bundled JSON file
  Future<List<MenuItem>> _loadFromAssets() async {
    try {
      // Load the JSON file from assets
      final String jsonString = await rootBundle.loadString('assets/food_list.json');
      
      // Parse the JSON
      final List<dynamic> jsonList = json.decode(jsonString);
      
      // Convert to MenuItem objects and shuffle them
      final items = jsonList
          .map((json) => MenuItem.fromJson(json as Map<String, dynamic>))
          .toList();
      
      // Shuffle the items to randomize order
      items.shuffle(Random());
      return items;
    } catch (e) {
      throw Exception('Failed to load menu from assets: $e');
    }
  }

  /// Syncs menu items with backend API (for future implementation)
  /// This method would fetch from GET /v1/menu and update local DB
  Future<void> syncWithBackend() async {
    // TODO: Implement API sync functionality
    // Example implementation:
    // try {
    //   final response = await http.get(Uri.parse('https://api.example.com/v1/menu'));
    //   if (response.statusCode == 200) {
    //     final List<dynamic> jsonList = json.decode(response.body);
    //     final items = jsonList.map((json) => MenuItem.fromJson(json)).toList();
    //     
    //     // Clear existing items and insert new ones
    //     await _databaseHelper.clearMenuItems();
    //     await _databaseHelper.insertMenuItems(items);
    //   }
    // } catch (e) {
    //   // Handle network errors gracefully
    //   print('Failed to sync with backend: $e');
    // }
  }

  /// Clears all cached menu items
  Future<void> clearCache() async {
    await _databaseHelper.clearMenuItems();
  }
}