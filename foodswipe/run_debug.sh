#!/bin/bash

echo "Starting FoodSwipe in debug mode..."

# Check if Flutter is in PATH
if ! command -v flutter &> /dev/null; then
    echo "Flutter not found in PATH"
    echo "Trying common Flutter locations..."
    
    # Try common Flutter locations
    if [ -f "$HOME/.flutter/bin/flutter" ]; then
        export PATH="$HOME/.flutter/bin:$PATH"
    elif [ -f "$HOME/flutter/bin/flutter" ]; then
        export PATH="$HOME/flutter/bin:$PATH"
    elif [ -f "/usr/local/flutter/bin/flutter" ]; then
        export PATH="/usr/local/flutter/bin:$PATH"
    else
        echo "Flutter SDK not found. Please ensure Flutter is installed."
        echo "Visit https://flutter.dev/docs/get-started/install for installation instructions."
        exit 1
    fi
fi

# Navigate to project directory
cd "$(dirname "$0")"

# Clean any previous builds
echo "Cleaning previous builds..."
flutter clean

# Get dependencies
echo "Getting dependencies..."
flutter pub get

# Run in debug mode
echo "Running in debug mode..."
flutter run --debug

# Alternative command if the above doesn't work:
# flutter run -d macos --debug