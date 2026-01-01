# FFmpeg Bundling Implementation

## Overview

This document explains how FFmpeg is bundled with the HLS Video Converter app, eliminating the need for users to install FFmpeg separately.

## Implementation Details

### 1. FFmpeg Manager Service (`lib/services/ffmpeg_manager.dart`)

The `FFmpegManager` class handles:
- **Automatic Detection**: Checks for bundled FFmpeg binaries
- **Asset Extraction**: Extracts FFmpeg from app assets to writable location
- **Platform Support**: Handles macOS, Windows, and Linux binaries
- **Fallback Support**: Falls back to system FFmpeg if bundled version fails
- **Singleton Pattern**: Ensures single instance across the app

### 2. Binary Management

**Storage Location**: 
- Extracted to: `Application Support/ffmpeg/`
- Platform-specific executables:
  - macOS: `ffmpeg`
  - Windows: `ffmpeg.exe`
  - Linux: `ffmpeg`

**Asset Structure**:
```
assets/ffmpeg/
├── macos/ffmpeg      (~76MB)
├── windows/ffmpeg.exe (~183MB)
└── linux/ffmpeg      (~184MB)
```

### 3. Automatic Download System

**Setup Script**: `scripts/setup_ffmpeg.py`
- Downloads latest FFmpeg builds from trusted sources
- Extracts platform-specific binaries
- Handles different archive formats (zip, tar.xz)
- Validates downloaded binaries

**Sources**:
- **macOS**: evermeet.cx (official static builds)
- **Windows/Linux**: BtbN/FFmpeg-Builds (GitHub releases)

### 4. Integration with Conversion Service

The `ConversionService` now:
- Uses `FFmpegManager` to get the correct FFmpeg path
- Handles initialization errors gracefully
- Provides user feedback during FFmpeg setup
- Falls back to system FFmpeg if needed

### 5. User Experience Improvements

**Status Indicators**:
- FFmpeg initialization status bar
- Loading states in the drop zone
- Clear error messages with retry options
- Automatic retry mechanisms

**No Setup Required**:
- App works immediately after download
- No technical knowledge needed
- Consistent experience across installations

## File Sizes and Performance

### Binary Sizes
- **macOS**: 76.4 MB (Universal binary)
- **Windows**: 183.4 MB (64-bit)
- **Linux**: 184.3 MB (64-bit)

### Total App Sizes
- **macOS**: ~200 MB (with Flutter framework)
- **Windows**: ~300 MB (with Flutter framework)
- **Linux**: ~300 MB (with Flutter framework)

### Performance Impact
- **First Launch**: 2-3 seconds for FFmpeg extraction
- **Subsequent Launches**: Instant (cached binary)
- **Memory Usage**: Minimal overhead (binary loaded on demand)
- **Conversion Speed**: Same as system FFmpeg

## Development Workflow

### For Developers

1. **Clone Repository**:
   ```bash
   git clone <repo>
   cd convert_to_hls
   ```

2. **Auto-setup** (first run):
   ```bash
   ./run.sh  # Downloads FFmpeg automatically
   ```

3. **Manual Setup**:
   ```bash
   python3 scripts/setup_ffmpeg.py
   flutter pub get
   flutter run -d macos
   ```

### For CI/CD

```yaml
- name: Setup FFmpeg
  run: python3 scripts/setup_ffmpeg.py

- name: Build App
  run: flutter build macos --release
```

## Version Control

### Git LFS (Recommended)
```bash
git lfs track 'assets/ffmpeg/**'
git add .gitattributes
```

### Alternative: Download on Build
- Keep binaries out of repo
- Download during CI/CD build process
- Reduces repository size

## Security Considerations

### Binary Verification
- Downloads from trusted sources only
- Validates executables before use
- Checks FFmpeg version on extraction

### Permissions
- Binaries stored in user application directory
- No system-wide installation required
- Proper executable permissions set automatically

### Sandboxing
- Works within app sandbox restrictions
- No network access required after download
- Self-contained execution environment

## Troubleshooting

### Common Issues

1. **"FFmpeg initialization failed"**
   - Solution: Restart app, check disk space
   - Fallback: Uses system FFmpeg if available

2. **Large app size**
   - Expected: FFmpeg binaries are large
   - Benefit: No separate installation needed

3. **Slow first launch**
   - Expected: Binary extraction takes time
   - Subsequent launches are instant

### Debug Information

Enable debug logging in `FFmpegManager`:
```dart
print('FFmpeg path: $ffmpegPath');
print('FFmpeg version: $version');
```

## Benefits for End Users

### Zero Configuration
- Download and run immediately
- No technical setup required
- Works offline after installation

### Reliability
- Consistent FFmpeg version across installations
- No conflicts with system FFmpeg
- Guaranteed compatibility

### User Experience
- Professional app feel
- No error messages about missing dependencies
- Smooth onboarding experience

## Future Enhancements

### Potential Improvements
1. **Delta Updates**: Only update changed binaries
2. **Compression**: Further reduce binary sizes
3. **Lazy Loading**: Download binaries on first use
4. **Version Management**: Support multiple FFmpeg versions

### Platform Expansion
- ARM64 Windows support
- Additional Linux distributions
- Mobile platform support (iOS/Android)

## Conclusion

Bundling FFmpeg transforms the app from a developer tool requiring setup into a consumer-ready application. The ~200-300MB app size is justified by the elimination of user setup requirements and the guarantee of a consistent, reliable video conversion experience.