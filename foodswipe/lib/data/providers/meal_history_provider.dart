import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/meal_history.dart';
import '../models/menu_item.dart';

/// Provider for managing meal history
final mealHistoryProvider = StateNotifierProvider<MealHistoryNotifier, List<MealHistory>>((ref) {
  return MealHistoryNotifier();
});

/// State notifier for managing meal history
class MealHistoryNotifier extends StateNotifier<List<MealHistory>> {
  static const String _historyKey = 'meal_history';
  static const int _maxHistoryItems = 100;

  MealHistoryNotifier() : super([]) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historyJson = prefs.getString(_historyKey);
      
      if (historyJson != null && historyJson.isNotEmpty) {
        final List<dynamic> jsonList = json.decode(historyJson);
        final history = jsonList
            .map((json) => MealHistory.fromJson(json as Map<String, dynamic>))
            .toList();
        state = history;
        print('✅ Loaded ${history.length} meal history items');
      } else {
        print('📭 No meal history found in storage');
      }
    } catch (e) {
      print('❌ Failed to load meal history: $e');
      // Initialize empty state on error
      state = [];
    }
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = state.map((item) => item.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await prefs.setString(_historyKey, jsonString);
      print('💾 Saved ${state.length} meal history items');
    } catch (e) {
      print('❌ Failed to save meal history: $e');
    }
  }

  /// Add a meal to history with automatic meal type detection
  void addMealToHistory(MenuItem menuItem) {
    final mealHistory = MealHistory(
      menuItem: menuItem,
      date: DateTime.now(),
      mealType: MealType.getMealTypeByTime(),
    );

    // Add to beginning of list (most recent first)
    state = [mealHistory, ...state];

    // Limit history size
    if (state.length > _maxHistoryItems) {
      state = state.take(_maxHistoryItems).toList();
    }

    _saveHistory();
  }

  /// Add a meal to history with specific meal type
  void addMealToHistoryWithType(MenuItem menuItem, MealType mealType) {
    final mealHistory = MealHistory(
      menuItem: menuItem,
      date: DateTime.now(),
      mealType: mealType,
    );

    // Add to beginning of list (most recent first)
    state = [mealHistory, ...state];

    // Limit history size
    if (state.length > _maxHistoryItems) {
      state = state.take(_maxHistoryItems).toList();
    }

    _saveHistory();
  }

  /// Clear all meal history
  void clearHistory() {
    state = [];
    _saveHistory();
  }

  /// Manually reload history from storage (useful for debugging)
  Future<void> reloadHistory() async {
    await _loadHistory();
  }

  /// Get meals grouped by date
  Map<String, List<MealHistory>> get mealsByDate {
    final grouped = <String, List<MealHistory>>{};
    
    for (final meal in state) {
      final dateKey = meal.formattedDate;
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(meal);
    }
    
    return grouped;
  }

  /// Get count of how many times a specific food item has been selected
  int getSelectionCount(String itemId) {
    return state.where((meal) => meal.menuItem.id == itemId).length;
  }

  /// Check if an item has been selected before
  bool hasBeenSelected(String itemId) {
    return state.any((meal) => meal.menuItem.id == itemId);
  }

  /// Get the last selection date for an item
  DateTime? getLastSelectionDate(String itemId) {
    final meals = state.where((meal) => meal.menuItem.id == itemId).toList();
    if (meals.isEmpty) return null;
    
    // Sort by date descending and get the most recent
    meals.sort((a, b) => b.date.compareTo(a.date));
    return meals.first.date;
  }
}