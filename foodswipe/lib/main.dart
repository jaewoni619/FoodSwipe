import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui/screens/swipe_screen.dart';
import 'ui/screens/history_screen.dart';
import 'ui/screens/cravings_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ensure debug mode is enabled
  assert(() {
    // This code only runs in debug mode
    debugPrint('🚀 Running FoodSwipe in DEBUG mode');
    debugPrint('📱 Meal history will be saved to device storage');
    return true;
  }());
  
  runApp(
    const ProviderScope(
      child: FoodSwipeApp(),
    ),
  );
}

/// Main application widget
class FoodSwipeApp extends StatelessWidget {
  const FoodSwipeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodSwipe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Warm pastel color scheme
        primarySwatch: Colors.orange,
        primaryColor: const Color(0xFFFF9F7F), // Soft peach
        
        // Color palette - warm pastels
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFFF9F7F), // Soft peach
          secondary: Color(0xFFFFE4B5), // Moccasin
          surface: Color(0xFFFFF8F0), // Cream white
          error: Color(0xFFE57373), // Soft red
        ),
        
        // Typography
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4A4A4A), // Soft dark gray
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A4A4A),
            letterSpacing: -0.3,
          ),
          headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A4A4A),
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4A4A4A),
          ),
          titleMedium: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4A4A4A),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFF6A6A6A), // Medium gray
            height: 1.5,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFF6A6A6A),
            height: 1.5,
          ),
        ),
        
        // AppBar theme
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF4A4A4A),
        ),
        
        // Elevated button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF9F7F),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 14,
            ),
            elevation: 0,
          ),
        ),
        
        // Card theme
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          color: Colors.white,
        ),
        
        // Icon theme
        iconTheme: const IconThemeData(
          color: Color(0xFF6A6A6A),
        ),
        
        // Background color
        scaffoldBackgroundColor: const Color(0xFFFAF6F2),
      ),
      home: const MainScreen(),
    );
  }
}

/// Main screen with bottom navigation
class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 1; // Start with swipe screen (middle tab)

  List<Widget> get _screens => [
    const HistoryScreen(),
    const SwipeScreen(),
    CravingsListScreen(
      onBackToSwiping: () {
        setState(() {
          _currentIndex = 1; // Switch to Swipe tab
        });
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFFF9F7F),
        unselectedItemColor: const Color(0xFF6A6A6A),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swipe),
            label: 'Swipe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Cravings',
          ),
        ],
      ),
    );
  }
}