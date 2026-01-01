#!/bin/bash

echo "🎬 Starting HLS Video Converter with bundled FFmpeg..."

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

# Get dependencies if needed
if [ ! -d ".dart_tool" ]; then
    echo "📦 Getting dependencies..."
    flutter pub get
fi

# Run the app
echo "🚀 Launching app with bundled FFmpeg..."
if [[ "$OSTYPE" == "darwin"* ]]; then
    flutter run -d macos
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    flutter run -d windows
else
    flutter run -d linux
fi