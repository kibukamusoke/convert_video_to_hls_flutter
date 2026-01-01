#!/bin/bash

echo "🚀 Building HLS Video Converter with bundled FFmpeg..."

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Check if FFmpeg binaries exist, if not download them
if [ ! -f "assets/ffmpeg/macos/ffmpeg" ] || [ ! -f "assets/ffmpeg/windows/ffmpeg.exe" ] || [ ! -f "assets/ffmpeg/linux/ffmpeg" ]; then
    echo "📦 FFmpeg binaries not found. Downloading..."
    python3 scripts/setup_ffmpeg.py
    if [ $? -ne 0 ]; then
        echo "❌ Failed to download FFmpeg binaries"
        exit 1
    fi
fi

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Build for macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "🍎 Building for macOS with bundled FFmpeg..."
    flutter build macos --release
    echo "✅ macOS build complete! Find it in: build/macos/Build/Products/Release/"
    
    # Show app size
    if [ -d "build/macos/Build/Products/Release/convert_to_hls.app" ]; then
        app_size=$(du -sh "build/macos/Build/Products/Release/convert_to_hls.app" | cut -f1)
        echo "📏 App size: $app_size"
    fi
fi

# Build for Windows (if on Windows or cross-compilation is set up)
if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    echo "🪟 Building for Windows with bundled FFmpeg..."
    flutter build windows --release
    echo "✅ Windows build complete! Find it in: build/windows/x64/runner/Release/"
    
    # Show app size
    if [ -d "build/windows/x64/runner/Release" ]; then
        app_size=$(du -sh "build/windows/x64/runner/Release" | cut -f1)
        echo "📏 App size: $app_size"
    fi
fi

echo ""
echo "🎉 Build complete!"
echo "💡 Your app now includes FFmpeg - no separate installation needed!"
echo "📦 Users can run the app immediately without any setup."