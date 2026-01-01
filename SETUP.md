# Quick Setup Guide - FFmpeg Bundled! 🎉

## No Prerequisites Needed!

**This app includes FFmpeg** - no separate installation required! Just download and run.

## For End Users

1. **Download the app** from releases
2. **Double-click to run** - that's it!
3. **Start converting** videos immediately

The app will automatically initialize its bundled FFmpeg on first launch.

## For Developers

### Prerequisites

1. **Install Flutter** (if not already installed):
   - Follow the [Flutter installation guide](https://docs.flutter.dev/get-started/install)
   - Ensure Flutter is in your PATH

2. **Python 3** (for downloading FFmpeg binaries during development)

### Quick Start

1. **Clone and setup**:
   ```bash
   git clone <repository-url>
   cd convert_to_hls
   ```

2. **Run the app** (FFmpeg downloads automatically):
   ```bash
   ./run.sh
   ```

3. **Build for distribution**:
   ```bash
   ./build.sh
   ```

### Manual Commands

```bash
# Download FFmpeg binaries (if needed)
python3 scripts/setup_ffmpeg.py

# Get dependencies
flutter pub get

# Run on macOS
flutter run -d macos

# Build for macOS
flutter build macos --release

# Build for Windows (on Windows)
flutter build windows --release
```

## What's Included

The app bundles FFmpeg binaries for all platforms:
- **macOS**: Universal binary (~76MB)
- **Windows**: 64-bit binary (~183MB)  
- **Linux**: 64-bit binary (~184MB)

## App Features

- **Zero Setup**: No FFmpeg installation needed
- **Drag & Drop**: Drop video files directly into the app
- **Multiple Formats**: Supports MP4, AVI, MOV, MKV, WMV
- **Batch Processing**: Convert multiple files at once
- **Real-time Progress**: See conversion progress with animations
- **HLS Output**: Creates .m3u8 playlist and .ts segment files
- **Modern UI**: Beautiful interface with light/dark theme support

## Distribution

### App Sizes (with bundled FFmpeg)
- **macOS**: ~200MB total
- **Windows**: ~300MB total
- **Linux**: ~300MB total

### Benefits for Users
- **No technical knowledge required**
- **Works offline** - no internet needed after download
- **Consistent experience** across all installations
- **No version conflicts** with system FFmpeg

## Troubleshooting

- **"Initializing FFmpeg" stuck**: Restart the app
- **Build fails**: Run `flutter doctor` to check Flutter setup
- **Large app size**: This is normal due to bundled FFmpeg binaries
- **Conversion fails**: Check file permissions and available disk space

## Development Notes

- FFmpeg binaries are downloaded automatically during development
- Use Git LFS for version control of large binaries (optional)
- Binaries are platform-specific and automatically selected at runtime