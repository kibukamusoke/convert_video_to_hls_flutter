#!/bin/bash

set -e

echo "🎬 Downloading FFmpeg binaries for packaging..."

# Create assets directory structure
mkdir -p assets/ffmpeg/{macos,windows,linux}

# Function to download and extract FFmpeg
download_ffmpeg() {
    local platform=$1
    local url=$2
    local output_dir=$3
    local executable_name=$4
    
    echo "📥 Downloading FFmpeg for $platform..."
    
    # Create temp directory
    temp_dir=$(mktemp -d)
    cd "$temp_dir"
    
    # Download
    if [[ $url == *.zip ]]; then
        curl -L -o ffmpeg.zip "$url"
        unzip -q ffmpeg.zip
    elif [[ $url == *.tar.xz ]]; then
        curl -L -o ffmpeg.tar.xz "$url"
        tar -xf ffmpeg.tar.xz
    elif [[ $url == *.7z ]]; then
        curl -L -o ffmpeg.7z "$url"
        7z x ffmpeg.7z > /dev/null
    fi
    
    # Find the FFmpeg executable
    ffmpeg_path=$(find . -name "$executable_name" -type f | head -1)
    
    if [[ -z "$ffmpeg_path" ]]; then
        echo "❌ Could not find $executable_name in downloaded archive"
        exit 1
    fi
    
    # Copy to assets
    cp "$ffmpeg_path" "$output_dir/$executable_name"
    
    # Cleanup
    cd - > /dev/null
    rm -rf "$temp_dir"
    
    echo "✅ $platform FFmpeg downloaded and extracted"
}

# Get the project root directory
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

# macOS (Intel + Apple Silicon universal binary)
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "🍎 Downloading macOS FFmpeg..."
    
    # Download FFmpeg static build for macOS
    MACOS_URL="https://evermeet.cx/ffmpeg/getrelease/zip"
    
    temp_dir=$(mktemp -d)
    cd "$temp_dir"
    curl -L -o ffmpeg-macos.zip "$MACOS_URL"
    unzip -q ffmpeg-macos.zip
    
    cp ffmpeg "$PROJECT_ROOT/assets/ffmpeg/macos/ffmpeg"
    chmod +x "$PROJECT_ROOT/assets/ffmpeg/macos/ffmpeg"
    
    cd "$PROJECT_ROOT"
    rm -rf "$temp_dir"
    
    echo "✅ macOS FFmpeg downloaded"
fi

# Windows (64-bit)
echo "🪟 Downloading Windows FFmpeg..."
WINDOWS_URL="https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip"

temp_dir=$(mktemp -d)
cd "$temp_dir"
curl -L -o ffmpeg-windows.zip "$WINDOWS_URL"
unzip -q ffmpeg-windows.zip

# Find the ffmpeg.exe file
ffmpeg_path=$(find . -name "ffmpeg.exe" -type f | head -1)
if [[ -n "$ffmpeg_path" ]]; then
    cp "$ffmpeg_path" "$PROJECT_ROOT/assets/ffmpeg/windows/ffmpeg.exe"
    echo "✅ Windows FFmpeg downloaded"
else
    echo "❌ Could not find ffmpeg.exe in Windows archive"
fi

cd "$PROJECT_ROOT"
rm -rf "$temp_dir"

# Linux (64-bit)
echo "🐧 Downloading Linux FFmpeg..."
LINUX_URL="https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz"

temp_dir=$(mktemp -d)
cd "$temp_dir"
curl -L -o ffmpeg-linux.tar.xz "$LINUX_URL"
tar -xf ffmpeg-linux.tar.xz

# Find the ffmpeg binary
ffmpeg_path=$(find . -name "ffmpeg" -type f | head -1)
if [[ -n "$ffmpeg_path" ]]; then
    cp "$ffmpeg_path" "$PROJECT_ROOT/assets/ffmpeg/linux/ffmpeg"
    chmod +x "$PROJECT_ROOT/assets/ffmpeg/linux/ffmpeg"
    echo "✅ Linux FFmpeg downloaded"
else
    echo "❌ Could not find ffmpeg binary in Linux archive"
fi

cd "$PROJECT_ROOT"
rm -rf "$temp_dir"

echo ""
echo "🎉 FFmpeg binaries downloaded successfully!"
echo ""
echo "📁 Files created:"
ls -la assets/ffmpeg/*/
echo ""
echo "📏 File sizes:"
du -h assets/ffmpeg/*/*

echo ""
echo "⚠️  Note: These are large files (~100MB each). Consider using Git LFS for version control."
echo "💡 To set up Git LFS:"
echo "   git lfs track 'assets/ffmpeg/**'"
echo "   git add .gitattributes"