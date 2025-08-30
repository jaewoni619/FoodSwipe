import '../../utils/image_name_mapper.dart';

/// Model class representing a menu item in the BiteRight app
class MenuItem {
  final String id;
  final String name;
  final String category;
  final String imageUrl;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
  });

  /// Creates a MenuItem from a Map (typically from database)
  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      imageUrl: map['imageUrl'] as String,
    );
  }

  /// Converts the MenuItem to a Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  /// Creates a MenuItem from JSON (for parsing from assets)
  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    return MenuItem(
      id: json['id'] as String,
      name: name,
      category: json['category'] as String,
      // Use local asset path instead of placeholder URL
      imageUrl: ImageNameMapper.getAssetPath(name),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MenuItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}