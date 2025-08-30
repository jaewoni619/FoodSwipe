# Debug Mode Instructions for FoodSwipe App

## How to Run in Debug Mode

### Option 1: VS Code (Recommended)
1. Open VS Code
2. Open the project folder: `/Users/jangjaewon/Desktop/Bearly Coding Lab/projects/foodswipe_bundle/foodswipe`
3. Install the Flutter extension if not already installed
4. Press `F5` or click Run > Start Debugging
5. Select "foodswipe (debug)" from the dropdown if prompted

### Option 2: Android Studio / IntelliJ IDEA
1. Open Android Studio or IntelliJ IDEA
2. Open the project folder
3. Click the green Run button or press `Shift + F10`
4. Make sure "Debug" mode is selected in the toolbar

### Option 3: Xcode (for iOS/macOS)
1. Open Terminal in the project directory
2. Run: `open ios/Runner.xcworkspace` (for iOS) or `open macos/Runner.xcworkspace` (for macOS)
3. In Xcode, click the Play button to run in debug mode

### Option 4: Command Line (if Flutter is installed)
If Flutter is installed but not in PATH, try these commands:

```bash
# Find Flutter
export PATH="$HOME/flutter/bin:$PATH"  # or wherever Flutter is installed

# Run in debug mode
flutter run --debug

# For specific platform
flutter run --debug -d macos  # for macOS
flutter run --debug -d chrome  # for web
```

## Debug Mode Features
When running in debug mode, you'll have:
- Hot reload (press 'r' in terminal)
- Hot restart (press 'R' in terminal)
- Debug banner in top-right corner
- Detailed error messages
- Performance overlay options
- Widget inspector

## Troubleshooting

### Flutter not found
1. Download Flutter SDK from https://flutter.dev
2. Extract to a location like `$HOME/flutter`
3. Add to PATH: `export PATH="$HOME/flutter/bin:$PATH"`
4. Run `flutter doctor` to verify installation

### Build errors
1. Clean the project: `flutter clean`
2. Get dependencies: `flutter pub get`
3. Try again

### Platform-specific issues
- **iOS**: May need to open Xcode and accept licenses
- **Android**: May need to accept Android licenses: `flutter doctor --android-licenses`
- **macOS**: May need to enable Developer Mode in System Settings

## Verification
You'll know you're in debug mode when:
1. You see "Running in DEBUG mode" in the console
2. The debug banner appears in the top-right corner of the app
3. Hot reload is available
4. You can see detailed error messages with stack traces