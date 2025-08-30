import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../models/menu_item.dart';
import '../repositories/menu_repository.dart';
import 'cravings_provider.dart';

/// State notifier for managing menu items
class MenuNotifier extends StateNotifier<AsyncValue<List<MenuItem>>> {
  final MenuRepository _repository;
  final Ref _ref;
  List<MenuItem>? _allItems; // Store all items for reset functionality
  List<MenuItem>? _dailyShuffledItems; // Store today's shuffled order
  final Set<String> _swipedItemIds = <String>{}; // Track swiped items
  int _currentPosition = 0; // Track current position in the card stack
  
  static const String _shuffleDateKey = 'last_shuffle_date';
  static const String _shuffledOrderKey = 'daily_shuffled_order';
  static const String _currentPositionKey = 'current_position';
  static const String _swipedItemsKey = 'swiped_items_today';

  MenuNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    _loadMenuItems();
  }

  /// Loads menu items from the repository
  Future<void> _loadMenuItems() async {
    try {
      state = const AsyncValue.loading();
      final items = await _repository.fetchMenuItems();
      _allItems = List.from(items); // Store a copy of all items
      
      // Check if we need a new daily shuffle
      await _checkAndApplyDailyShuffle();
      
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
  
  /// Check if we need a new shuffle for today and apply it
  Future<void> _checkAndApplyDailyShuffle() async {
    final prefs = await SharedPreferences.getInstance();
    final lastShuffleDate = prefs.getString(_shuffleDateKey);
    final today = _getTodayDateString();
    
    if (lastShuffleDate != today) {
      // New day - create new shuffle
      print('🎲 New day detected - shuffling items for $today');
      await _createNewDailyShuffle();
    } else {
      // Same day - restore previous state
      print('📅 Same day - restoring position');
      await _restoreDailyState();
    }
  }
  
  /// Create a new daily shuffle
  Future<void> _createNewDailyShuffle() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Shuffle items
    _dailyShuffledItems = List.from(_allItems!);
    _dailyShuffledItems!.shuffle(Random());
    
    // Reset position and swiped items
    _currentPosition = 0;
    _swipedItemIds.clear();
    
    // Save shuffle date and order
    await prefs.setString(_shuffleDateKey, _getTodayDateString());
    final orderIds = _dailyShuffledItems!.map((item) => item.id).toList();
    await prefs.setStringList(_shuffledOrderKey, orderIds);
    await prefs.setInt(_currentPositionKey, 0);
    await prefs.setStringList(_swipedItemsKey, []);
    
    state = AsyncValue.data(_dailyShuffledItems!);
  }
  
  /// Restore the daily state from storage
  Future<void> _restoreDailyState() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Restore shuffled order
    final orderIds = prefs.getStringList(_shuffledOrderKey);
    if (orderIds != null && orderIds.isNotEmpty) {
      // Recreate shuffled list from saved order
      _dailyShuffledItems = [];
      for (final id in orderIds) {
        final item = _allItems!.firstWhere((item) => item.id == id);
        _dailyShuffledItems!.add(item);
      }
    } else {
      // Fallback to creating new shuffle if no saved order
      await _createNewDailyShuffle();
      return;
    }
    
    // Restore position
    _currentPosition = prefs.getInt(_currentPositionKey) ?? 0;
    
    // Restore swiped items
    final swipedIds = prefs.getStringList(_swipedItemsKey) ?? [];
    _swipedItemIds.clear();
    _swipedItemIds.addAll(swipedIds);
    
    state = AsyncValue.data(_dailyShuffledItems!);
  }
  
  /// Get today's date as a string
  String _getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
  
  /// Auto-reshuffle when all items have been swiped
  Future<void> _autoReshuffle() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Shuffle items again
    _dailyShuffledItems = List.from(_allItems!);
    _dailyShuffledItems!.shuffle(Random());
    
    // Reset position and swiped items
    _currentPosition = 0;
    _swipedItemIds.clear();
    
    // Save the new shuffle order (but keep the same date)
    final orderIds = _dailyShuffledItems!.map((item) => item.id).toList();
    await prefs.setStringList(_shuffledOrderKey, orderIds);
    await prefs.setInt(_currentPositionKey, 0);
    await prefs.setStringList(_swipedItemsKey, []);
    
    print('✨ Auto-reshuffle complete! Starting fresh with shuffled items.');
    
    state = AsyncValue.data(_dailyShuffledItems!);
  }

  /// Adds an item to cravings without removing it from the current session
  void addItemToCravings(MenuItem item) {
    _ref.read(cravingsProvider.notifier).addToCravings(item);
  }

  /// Records that an item was swiped (for persistence only - does NOT remove from UI)
  void recordSwipedItem(String itemId) async {
    _swipedItemIds.add(itemId);
    _currentPosition++; // Increment position when item is swiped
    
    // Save position and swiped items to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentPositionKey, _currentPosition);
    await prefs.setStringList(_swipedItemsKey, _swipedItemIds.toList());
    
    print('📍 Position saved: $_currentPosition/${_dailyShuffledItems?.length ?? 0}');
    
    // Check if all items have been swiped
    if (_dailyShuffledItems != null && _currentPosition >= _dailyShuffledItems!.length) {
      print('🎉 All items swiped! Auto-reshuffling...');
      // Create new shuffle but keep the same day (don't reset the date)
      await _autoReshuffle();
    }
    
    // Do NOT remove from state - let CardSwiper handle UI removal
  }

  /// Get current position in the card stack
  int get currentPosition => _currentPosition;

  /// Handles swipe action on a menu item (legacy method for backwards compatibility)
  /// If swiped right, adds to cravings list
  /// In both cases, removes the item from current session
  void handleSwipe(String itemId, bool isSwipeRight) {
    state.whenData((items) {
      // Find the swiped item
      final swipedItem = items.firstWhere(
        (item) => item.id == itemId,
        orElse: () => throw Exception('Item not found'),
      );

      // If swiped right, add to cravings
      if (isSwipeRight) {
        _ref.read(cravingsProvider.notifier).addToCravings(swipedItem);
      }

      // Remove the item from current list
      final updatedItems = items.where((item) => item.id != itemId).toList();
      state = AsyncValue.data(updatedItems);
    });
  }

  /// Resets the menu items to show all items again
  void resetItems() async {
    _swipedItemIds.clear(); // Clear swiped items tracking
    _currentPosition = 0; // Reset position
    
    // Save reset state to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentPositionKey, 0);
    await prefs.setStringList(_swipedItemsKey, []);
    
    if (_dailyShuffledItems != null) {
      state = AsyncValue.data(List.from(_dailyShuffledItems!));
    } else if (_allItems != null) {
      state = AsyncValue.data(List.from(_allItems!));
    } else {
      _loadMenuItems();
    }
  }

  /// Refreshes menu items from the repository
  Future<void> refresh() async {
    await _loadMenuItems();
  }
}

/// Provider for menu items
final menuProvider = StateNotifierProvider<MenuNotifier, AsyncValue<List<MenuItem>>>((ref) {
  final repository = MenuRepository();
  return MenuNotifier(repository, ref);
});