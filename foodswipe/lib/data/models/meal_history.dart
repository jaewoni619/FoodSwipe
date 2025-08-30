import 'menu_item.dart';

/// Represents a meal history entry with date and meal type
class MealHistory {
  final MenuItem menuItem;
  final DateTime date;
  final MealType mealType;

  MealHistory({
    required this.menuItem,
    required this.date,
    required this.mealType,
  });

  Map<String, dynamic> toJson() => {
        'menuItem': menuItem.toMap(),
        'date': date.toIso8601String(),
        'mealType': mealType.name,
      };

  factory MealHistory.fromJson(Map<String, dynamic> json) => MealHistory(
        menuItem: MenuItem.fromMap(json['menuItem']),
        date: DateTime.parse(json['date'] as String),
        mealType: MealType.values.firstWhere(
          (e) => e.name == json['mealType'],
          orElse: () => MealType.lunch,
        ),
      );

  /// Get formatted date string
  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(date.year, date.month, date.day);
    
    if (itemDate == today) {
      return 'Today';
    } else if (itemDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

/// Enum for meal types based on time of day
enum MealType {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  midnightSnack('Midnight Snack');

  const MealType(this.displayName);
  final String displayName;

  /// Determine meal type based on current time
  static MealType getMealTypeByTime() {
    final hour = DateTime.now().hour;
    
    if (hour >= 6 && hour < 11) {
      return MealType.breakfast;
    } else if (hour >= 11 && hour < 17) {
      return MealType.lunch;
    } else if (hour >= 17 && hour < 22) {
      return MealType.dinner;
    } else {
      // 10 PM to 6 AM is midnight snack time
      return MealType.midnightSnack;
    }
  }
}