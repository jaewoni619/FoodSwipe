import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import '../../data/providers/menu_provider.dart';
import '../widgets/food_card.dart';
import 'settings_screen.dart';

/// Main screen where users swipe through food cards
class SwipeScreen extends ConsumerStatefulWidget {
  const SwipeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends ConsumerState<SwipeScreen> {
  final CardSwiperController _cardController = CardSwiperController();
  
  // Define custom colors
  static const Color yumColor = Color(0xFFFF9F7F); // Warm orange
  static const Color maybeLaterColor = Color(0xFF87CEEB); // Sky blue

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Clean minimal header
            Padding(
              padding: const EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0, bottom: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Spacer(),
                  Text(
                    'What sounds good? 🤤',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2C2C2C),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.settings,
                      color: Color(0xFF2C2C2C),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Main content
            Expanded(
              child: menuState.when(
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 100,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "You've viewed all items!",
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Check your likes or reset to see items again.',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton.icon(
                            onPressed: () {
                              ref.read(menuProvider.notifier).resetItems();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('See All Items Again'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Expanded(
                          child: CardSwiper(
                            controller: _cardController,
                            cardsCount: items.length,
                            initialIndex: ref.read(menuProvider.notifier).currentPosition,
                            numberOfCardsDisplayed: items.length > 1 ? 2 : 1,
                            backCardOffset: const Offset(0, 30),
                            padding: const EdgeInsets.all(24.0),
                            cardBuilder: (context, index, horizontalThresholdPercentage, verticalThresholdPercentage) {
                              // Calculate swipe progress (-100 to 100, negative = left, positive = right)
                              final swipeProgress = horizontalThresholdPercentage;
                              final isSwipingRight = swipeProgress > 0;
                              final opacity = (swipeProgress.abs() / 100).clamp(0.0, 0.3);
                              
                              return Stack(
                                children: [
                                  // The actual food card
                                  FoodCard(menuItem: items[index]),
                                  
                                  // Translucent overlay that appears during swipe
                                  if (swipeProgress != 0)
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          color: isSwipingRight 
                                            ? yumColor.withOpacity(opacity)
                                            : maybeLaterColor.withOpacity(opacity),
                                        ),
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.9),
                                              borderRadius: BorderRadius.circular(20),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.1),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  isSwipingRight ? Icons.favorite : Icons.schedule,
                                                  color: isSwipingRight ? yumColor : maybeLaterColor,
                                                  size: 24,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  isSwipingRight ? 'Yum!' : 'Maybe Later',
                                                  style: TextStyle(
                                                    color: isSwipingRight ? yumColor : maybeLaterColor,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                            onSwipe: (previousIndex, currentIndex, direction) {
                              final isSwipeRight = direction == CardSwiperDirection.right;
                              final swipedItem = items[previousIndex];
                              
                              // Check if this item was already swiped (shouldn't happen, but safety check)
                              final menuNotifier = ref.read(menuProvider.notifier);
                              if (previousIndex < menuNotifier.currentPosition) {
                                // This item was already swiped, skip it
                                return true;
                              }
                              
                              // ONLY record for persistence - do NOT remove from UI
                              menuNotifier.recordSwipedItem(swipedItem.id);
                              
                              // Add to cravings if right swipe
                              if (isSwipeRight) {
                                menuNotifier.addItemToCravings(swipedItem);
                              }
                              
                              return true;
                            },
                            isLoop: false,
                            allowedSwipeDirection: const AllowedSwipeDirection.symmetric(horizontal: true),
                            // Custom card rotation - tilt from top
                            scale: 0.9,
                            threshold: 50,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Action buttons with text
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Maybe Later button
                            SizedBox(
                              width: 180,
                              height: 56,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _cardController.swipeLeft();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: maybeLaterColor,
                                  elevation: 2,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    side: BorderSide(color: maybeLaterColor.withOpacity(0.3), width: 2),
                                  ),
                                ),
                                icon: const Icon(Icons.schedule, size: 24),
                                label: const Text(
                                  'Maybe Later',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                            const SizedBox(width: 30),
                            // Yum button
                            SizedBox(
                              width: 180,
                              height: 56,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _cardController.swipeRight();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: yumColor,
                                  elevation: 2,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    side: BorderSide(color: yumColor.withOpacity(0.3), width: 2),
                                  ),
                                ),
                                icon: const Icon(Icons.favorite, size: 24),
                                label: const Text(
                                  'Yum!',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: ${error.toString()}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(menuProvider.notifier).refresh();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}