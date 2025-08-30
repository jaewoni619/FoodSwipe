import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/menu_item.dart';

/// State notifier for managing the cravings list
class CravingsNotifier extends StateNotifier<List<MenuItem>> {
  static const String _cravingsKey = 'cravings_list';
  
  CravingsNotifier() : super([]) {
    _loadCravings();
  }

  /// Loads saved cravings from SharedPreferences
  Future<void> _loadCravings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? cravingsJson = prefs.getString(_cravingsKey);
      
      if (cravingsJson != null) {
        final List<dynamic> jsonList = json.decode(cravingsJson);
        final cravings = jsonList
            .map((json) => MenuItem.fromJson(json as Map<String, dynamic>))
            .toList();
        state = cravings;
      }
    } catch (e) {
      // If loading fails, keep the empty list
      print('Failed to load cravings: $e');
    }
  }

  /// Saves current cravings to SharedPreferences
  Future<void> _saveCravings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = state.map((item) => item.toMap()).toList();
      await prefs.setString(_cravingsKey, json.encode(jsonList));
    } catch (e) {
      print('Failed to save cravings: $e');
    }
  }

  /// Adds a menu item to the cravings list
  void addToCravings(MenuItem item) {
    // Check if item already exists
    if (!state.any((craving) => craving.id == item.id)) {
      state = [...state, item];
      _saveCravings();
    }
  }

  /// Removes a menu item from the cravings list
  void removeFromCravings(String itemId) {
    state = state.where((item) => item.id != itemId).toList();
    _saveCravings();
  }

  /// Clears all cravings
  void clearCravings() {
    state = [];
    _saveCravings();
  }

  /// Checks if an item is in the cravings list
  bool isCraving(String itemId) {
    return state.any((item) => item.id == itemId);
  }
}

/// Provider for cravings list
final cravingsProvider = StateNotifierProvider<CravingsNotifier, List<MenuItem>>((ref) {
  return CravingsNotifier();
});