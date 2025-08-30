/// Maps food names to their actual image file names
class ImageNameMapper {
  /// Manual mappings for items where the automatic conversion doesn't work
  static const Map<String, String> _specialMappings = {
    // Handle parenthetical information
    'Bulgogi (Korean Marinated Beef)': 'bulgogi_korean_marinated_beef.jpg',
    'Dim Sum (Shu Mai & Har Gow)': 'dim_sum_shu_mai_har_gow.jpg',
    'Elote (Mexican Street Corn)': 'elote_mexican_street_corn.jpg',
    'Gyoza (Pan-Fried Dumplings)': 'gyoza_pan_fried_dumplings.jpg',
    'Japchae (Korean Glass Noodle Stir Fry)': 'japchae_korean_glass_noodle_stir_fry.jpg',
    'Kalbi (Korean BBQ Short Ribs)': 'kalbi_korean_bbq_short_ribs.jpg',
    'Potstickers (Pork Dumplings)': 'potstickers_pork_dumplings.jpg',
    'Shakshuka (Egg In Hell)': 'shakshuka_egg_in_hell.jpg',
    'Vietnamese Fresh Spring Rolls (Gỏi cuốn)': 'vietnamese_fresh_spring_rolls_gỏi_cuốn.jpg',
    
    // Handle hyphen preservation
    'Chicago-Style Deep Dish Pizza': 'chicago_style_deep_dish_pizza.jpg',
    'Detroit-Style Pizza': 'detroit_style_pizza.jpg',
    'Pan-Seared Salmon': 'pan_seared_salmon.jpg',
    'Pan-Seared Scallops': 'pan_seared_scallops.jpg',
    'Texas-Style BBQ Brisket': 'texas_style_bbq_brisket.jpg',
    
    // Handle special cases
    'Clam Chowder in a Sourdough Bowl': 'clam_chowder_in_a_sourdough_bowl.jpg',
    'Fig and Cheese Sandwich': 'fig_and_cheese_sandwich.jpg',
    'Swedish Meatballs': 'swedish_meatballs.jpg', // Changed from Swedish Meatball to Swedish Meatballs
    'Combination Pizza': 'dominos_extravaganzza_pizza.jpg',
    'Oysters with Lemon': 'oysters_rockefeller.jpg',
    'Spicy Chicken Sandwich': 'spicy_chicken_sandwich.jpg', // Changed from popeyes_spicy_chicken_sandwich.jpg
    'Caramel Macchiato': 'starbucks_caramel_macchiato.jpg',
    'Jalapeño Poppers': 'jalapeño_poppers.jpg',
    
    // Additional mappings for simplified names
    'Roast Beef Sandwich': 'roast_beef_sandwich.jpg',
    'Pretzel': 'pretzel.jpg',
    'Brownie': 'brownie.jpg',
    'Bavarian Cream Donuts': 'bavarian_cream_donuts.jpg',
    'Chicken Sandwich': 'chicken_sandwich.jpg',
    'Bacon Cheese Burger': 'bacon_cheese_burger.jpg',
    'Burrito Bowl': 'burrito_bowl.jpg',
    'Hot Dog': 'hot_dog.jpg',
    'Sushi Platter': 'sushi_platter.jpg',
    'Pop Corn': 'pop_corn.jpg',
    'Double Bacon Cheeseburger': 'double_bacon_cheeseburger.jpg',
    'Churros with Chocolate Sauce': 'churros_with_chocolate_sauce.jpg',
    'Frozen Yogurt': 'frozen_yogurt_parfait.jpg',
    'Assorted Dozen': 'assorted_dozen.jpg',
    'Salmon and Egg Bagel': 'salmon_and_egg_bagel.jpg',
    'Double Decker Burger': 'double_decker_burger.jpg',
    'Fried Chicken Bucket': 'fried_chicken_bucket.jpg',
    'Glazed Doughnuts': 'glazed_doughnuts.jpg',
    'Potato Pizza': 'potato_pizza.jpg',
    'Noodle Soup': 'noodle_soups.jpg',
    'Pasta with Clams': 'pasta_alle_vongole.jpg',
    'Strawberry Banana Smoothie': 'strawberry_banana_smoothie.jpg',
  };
  
  /// Get the image file name for a given food name
  static String getImageFileName(String foodName) {
    // Check if there's a special mapping
    if (_specialMappings.containsKey(foodName)) {
      return _specialMappings[foodName]!;
    }
    
    // Otherwise, use the standard conversion
    return _convertToFileName(foodName);
  }
  
  /// Standard conversion: lowercase, spaces to underscores, remove special chars, add .jpg
  static String _convertToFileName(String name) {
    return name
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^\w\s_]'), '') // Remove special characters except underscores
        .replaceAll(RegExp(r'_+'), '_') // Replace multiple underscores with single
        .trim() + '.jpg';
  }
  
  /// Get the full asset path for an image
  static String getAssetPath(String foodName) {
    final fileName = getImageFileName(foodName);
    return 'assets/images/$fileName';
  }
}