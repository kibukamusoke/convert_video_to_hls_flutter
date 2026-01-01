# HLS Video Converter

A beautiful desktop application built with Flutter that converts video files to HLS (HTTP Live Streaming) format. Works seamlessly on Mac and Windows with an intuitive drag-and-drop interface.

## ✨ Key Features

- 🎥 **Multi-format Support**: Convert MP4, AVI, MOV, MKV, WMV to HLS
- 🖱️ **Drag & Drop Interface**: Simply drag video files or click to browse
- 📊 **Real-time Progress**: Watch conversion progress with beautiful animations
- 🎨 **Modern UI**: Clean, responsive design with light/dark theme support
- ⚡ **Batch Processing**: Convert multiple videos simultaneously
- 📋 **Easy Output Access**: Copy output paths with one click
- 🔄 **Queue Management**: Add, remove, and monitor conversion tasks
- 🛡️ **Smart FFmpeg Detection**: Uses system FFmpeg or bundled version

## 🚀 Quick Start

### For macOS Users (Recommended)

1. **Install FFmpeg** (one-time setup):
   ```bash
   brew install ffmpeg
   ```

2. **Run the app**:
   ```bash
   git clone <repository-url>
   cd convert_to_hls
   ./run.sh
   ```

The app will automatically detect your FFmpeg installation and work perfectly!

### Alternative: Use Bundled FFmpeg

The app includes FFmpeg binaries, but macOS security restrictions may prevent them from running. If you see "Operation not permitted" errors, please install FFmpeg using the method above.

## 📋 Prerequisites

### For End Users
- **macOS**: Install FFmpeg with `brew install ffmpeg`
- **Windows**: FFmpeg will be bundled (or install separately)
- **Linux**: FFmpeg will be bundled (or install separately)

### For Developers
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.9.2+)
- Python 3 (for downloading FFmpeg binaries during development)

## 🛠️ Development Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd convert_to_hls
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Download FFmpeg binaries** (for bundling):
   ```bash
   python3 scripts/setup_ffmpeg.py
   ```

4. **Run the app**:
   ```bash
   flutter run -d macos    # For macOS
   flutter run -d windows  # For Windows
   ```

## 📦 Building for Distribution

### macOS
```bash
flutter build macos --release
```
**Output**: `build/macos/Build/Products/Release/convert_to_hls.app`

### Windows
```bash
flutter build windows --release
```
**Output**: `build/windows/x64/runner/Release/`

## 🎯 How It Works

1. **Launch**: App detects FFmpeg (system or bundled)
2. **Setup**: If needed, shows setup instructions
3. **Convert**: Drag video files or click to browse
4. **Monitor**: Watch real-time conversion progress
5. **Access**: Copy output paths or navigate to files

## 📁 HLS Output Format

Professional video conversion with:
- **Video Codec**: H.264 (libx264)
- **Audio Codec**: AAC
- **Segment Duration**: 10 seconds
- **Output Files**: 
  - `.m3u8` playlist file
  - `.ts` segment files

## 🎬 Supported Video Formats

- **MP4** (MPEG-4)
- **AVI** (Audio Video Interleave)
- **MOV** (QuickTime Movie)
- **MKV** (Matroska Video)
- **WMV** (Windows Media Video)

## 🏗️ Technical Architecture

- **Framework**: Flutter 3.9.2+ with Material Design 3
- **Video Processing**: FFmpeg (system or bundled)
- **Animations**: Flutter Animate for smooth transitions
- **File Handling**: Native file picker with drag-and-drop
- **Typography**: Bundled Inter font (offline-ready)
- **State Management**: Clean architecture with service layer

## 📂 Project Structure

```
lib/
├── main.dart                      # App entry point
├── screens/home_screen.dart       # Main interface
├── models/conversion_task.dart    # Data models
├── services/
│   ├── conversion_service.dart    # Video conversion logic
│   └── ffmpeg_manager.dart        # FFmpeg detection & management
└── widgets/                       # Reusable UI components
    ├── app_header.dart
    ├── drop_zone.dart
    ├── conversion_queue.dart
    ├── task_card.dart
    └── ffmpeg_setup_dialog.dart

assets/
├── ffmpeg/                        # Bundled FFmpeg binaries
│   ├── macos/ffmpeg              # macOS binary (~76MB)
│   ├── windows/ffmpeg.exe        # Windows binary (~183MB)
│   └── linux/ffmpeg              # Linux binary (~184MB)
└── fonts/                         # Bundled Inter font files
```

## 🔧 FFmpeg Strategy

The app uses a smart FFmpeg detection system:

1. **System FFmpeg** (preferred): Fastest, most reliable
2. **Bundled FFmpeg** (fallback): Works when system version unavailable
3. **Setup Dialog**: Guides users through installation if needed

### Why System FFmpeg is Better
- **Performance**: No extraction overhead
- **Security**: No macOS restrictions
- **Updates**: Always latest version
- **Reliability**: Proven system integration

## 🐛 Troubleshooting

### "FFmpeg not available"
- **macOS**: Run `brew install ffmpeg`
- **Windows**: App will try bundled version
- **Linux**: App will try bundled version

### "Operation not permitted" (macOS)
- This happens with bundled FFmpeg due to security restrictions
- **Solution**: Install system FFmpeg with `brew install ffmpeg`

### Conversion Fails
- Verify input video file isn't corrupted
- Ensure sufficient disk space for output
- Check file permissions in output directory

### Performance Issues
- Close other resource-intensive applications
- Convert smaller files or reduce simultaneous conversions
- Ensure adequate system memory (4GB+ recommended)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Test on both macOS and Windows
4. Ensure FFmpeg detection works properly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **FFmpeg Team** for the powerful video processing capabilities
- **Flutter Team** for the excellent cross-platform framework
- **Homebrew** for easy macOS package management
- **BtbN** for providing pre-built FFmpeg binaries
# convert_video_to_hls_flutter
