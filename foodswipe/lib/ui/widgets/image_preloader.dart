import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Widget that preloads images in the background
class ImagePreloader extends StatefulWidget {
  final List<String> imageUrls;
  final Widget child;

  const ImagePreloader({
    Key? key,
    required this.imageUrls,
    required this.child,
  }) : super(key: key);

  @override
  State<ImagePreloader> createState() => _ImagePreloaderState();
}

class _ImagePreloaderState extends State<ImagePreloader> {
  @override
  void initState() {
    super.initState();
    _preloadImages();
  }

  @override
  void didUpdateWidget(ImagePreloader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrls != oldWidget.imageUrls) {
      _preloadImages();
    }
  }

  void _preloadImages() {
    // Preload up to 5 images at a time
    final urlsToPreload = widget.imageUrls.take(5);
    
    for (final url in urlsToPreload) {
      if (url.isNotEmpty) {
        // This will cache the images
        precacheImage(
          CachedNetworkImageProvider(url),
          context,
          onError: (error, stackTrace) {
            debugPrint('Failed to preload image: $url');
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Optimized image widget with loading states
class OptimizedFoodImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const OptimizedFoodImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _buildPlaceholder();
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      // Fade in animation for smooth loading
      fadeInDuration: const Duration(milliseconds: 300),
      fadeOutDuration: const Duration(milliseconds: 300),
      placeholder: (context, url) => _buildLoadingPlaceholder(),
      errorWidget: (context, url, error) => _buildErrorWidget(),
      // Memory cache settings
      memCacheWidth: 800,
      memCacheHeight: 600,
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
            const Color(0xFFFFF8F0),
            const Color(0xFFFFE4B5).withOpacity(0.3),
          ],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 48,
          color: Color(0xFFFFE4B5),
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFFFF8F0),
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const CircularProgressIndicator(
            color: Color(0xFFFF9F7F),
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        border: Border.all(
          color: const Color(0xFFFFE4B5).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported,
            size: 32,
            color: const Color(0xFFFFE4B5).withOpacity(0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Image unavailable',
            style: TextStyle(
              fontSize: 12,
              color: const Color(0xFF6A6A6A).withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}