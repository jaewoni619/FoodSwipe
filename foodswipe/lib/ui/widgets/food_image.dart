import 'package:flutter/material.dart';

/// Widget that displays food images from local assets
class FoodImage extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;

  const FoodImage({
    Key? key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imagePath.isEmpty) {
      return _buildPlaceholder();
    }

    // Check if it's an asset path
    if (imagePath.startsWith('assets/')) {
      return ClipRect(
        child: Image.asset(
          imagePath,
          width: width,
          height: height,
          fit: fit,
          alignment: Alignment.center,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Failed to load image: $imagePath');
            return _buildErrorWidget();
          },
        ),
      );
    }

    // Fallback for any network URLs
    return ClipRect(
      child: Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        alignment: Alignment.center,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildLoadingPlaceholder();
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE4B5).withOpacity(0.5),
            Color(0xFFFF9F7F).withOpacity(0.5),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.restaurant_menu,
          size: 48,
          color: Colors.white.withOpacity(0.8),
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
      ),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF9F7F)),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE4B5).withOpacity(0.3),
            Color(0xFFFF9F7F).withOpacity(0.3),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fastfood,
            size: 48,
            color: Color(0xFFFF9F7F),
          ),
          SizedBox(height: 8),
          Text(
            'Image not available',
            style: TextStyle(
              color: Color(0xFFFF9F7F),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}