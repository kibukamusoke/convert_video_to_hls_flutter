import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class FFmpegManager {
  static FFmpegManager? _instance;
  static FFmpegManager get instance => _instance ??= FFmpegManager._();
  FFmpegManager._();

  String? _ffmpegPath;
  bool _isInitialized = false;

  /// Get the path to the bundled FFmpeg executable
  Future<String?> getFFmpegPath() async {
    if (_isInitialized && _ffmpegPath != null) {
      return _ffmpegPath;
    }

    try {
      await _initializeFFmpeg();
      return _ffmpegPath;
    } catch (e) {
      print('Error initializing FFmpeg: $e');
      return null;
    }
  }

  /// Initialize FFmpeg by finding or extracting the bundled binary
  Future<void> _initializeFFmpeg() async {
    if (_isInitialized) return;

    print('Initializing FFmpeg...');

    // First, try to use system FFmpeg as it's more reliable
    if (await _checkSystemFFmpeg()) {
      print('Using system FFmpeg at: $_ffmpegPath');
      return;
    }

    print('System FFmpeg not found, trying bundled version...');

    // If no system FFmpeg, try to extract bundled version
    try {
      await _extractBundledFFmpeg();
    } catch (e) {
      print('Failed to extract bundled FFmpeg: $e');
      throw Exception('FFmpeg is not available. Please install FFmpeg with: brew install ffmpeg');
    }
  }

  /// Extract bundled FFmpeg to a writable location
  Future<void> _extractBundledFFmpeg() async {
    // Use a temporary directory that's more likely to allow execution
    final tempDir = await getTemporaryDirectory();
    final ffmpegDir = Directory(path.join(tempDir.path, 'ffmpeg_${DateTime.now().millisecondsSinceEpoch}'));
    
    if (!await ffmpegDir.exists()) {
      await ffmpegDir.create(recursive: true);
    }

    String executableName;
    String assetPath;

    if (Platform.isMacOS) {
      executableName = 'ffmpeg';
      assetPath = 'assets/ffmpeg/macos/ffmpeg';
    } else if (Platform.isWindows) {
      executableName = 'ffmpeg.exe';
      assetPath = 'assets/ffmpeg/windows/ffmpeg.exe';
    } else if (Platform.isLinux) {
      executableName = 'ffmpeg';
      assetPath = 'assets/ffmpeg/linux/ffmpeg';
    } else {
      throw UnsupportedError('Platform not supported');
    }

    final executablePath = path.join(ffmpegDir.path, executableName);
    final executableFile = File(executablePath);

    try {
      print('Extracting FFmpeg from: $assetPath');
      final byteData = await rootBundle.load(assetPath);
      final bytes = byteData.buffer.asUint8List();
      
      print('Writing ${bytes.length} bytes to: $executablePath');
      await executableFile.writeAsBytes(bytes);
      
      // Make executable on Unix-like systems
      if (Platform.isMacOS || Platform.isLinux) {
        final chmodResult = await Process.run('chmod', ['+x', executablePath]);
        if (chmodResult.exitCode != 0) {
          print('Warning: chmod failed: ${chmodResult.stderr}');
        }
      }

      // Wait a moment for file system to sync
      await Future.delayed(const Duration(milliseconds: 1000));

      if (await _isExecutableValid(executablePath)) {
        _ffmpegPath = executablePath;
        _isInitialized = true;
        print('FFmpeg successfully extracted and validated');
      } else {
        throw Exception('Extracted FFmpeg binary failed validation');
      }
    } catch (e) {
      print('Error extracting FFmpeg: $e');
      rethrow;
    }
  }

  /// Check if the extracted FFmpeg binary is valid
  Future<bool> _isExecutableValid(String executablePath) async {
    try {
      // Check if file exists and is executable
      final file = File(executablePath);
      if (!await file.exists()) {
        print('FFmpeg binary does not exist: $executablePath');
        return false;
      }

      // Check file size (FFmpeg should be at least 10MB)
      final fileSize = await file.length();
      if (fileSize < 10 * 1024 * 1024) {
        print('FFmpeg binary too small: ${fileSize} bytes');
        return false;
      }

      // Try to run FFmpeg with a simple command
      final result = await Process.run(
        executablePath, 
        ['-version'],
      ).timeout(const Duration(seconds: 15));
      
      final isValid = result.exitCode == 0 && 
                     result.stdout.toString().toLowerCase().contains('ffmpeg');
      
      if (!isValid) {
        print('FFmpeg validation failed. Exit code: ${result.exitCode}');
        print('Stdout: ${result.stdout}');
        print('Stderr: ${result.stderr}');
      }
      
      return isValid;
    } catch (e) {
      print('Error validating FFmpeg: $e');
      return false;
    }
  }

  /// Check if system FFmpeg is available as fallback
  Future<bool> _checkSystemFFmpeg() async {
    // Common FFmpeg installation paths
    final commonPaths = [
      'ffmpeg', // System PATH
      '/usr/local/bin/ffmpeg', // Intel Homebrew
      '/opt/homebrew/bin/ffmpeg', // Apple Silicon Homebrew
      '/usr/bin/ffmpeg', // System installation
      '/Applications/ffmpeg', // Manual installation
    ];

    for (final ffmpegPath in commonPaths) {
      try {
        print('Checking FFmpeg at: $ffmpegPath');
        final result = await Process.run(ffmpegPath, ['-version']).timeout(const Duration(seconds: 5));
        if (result.exitCode == 0 && result.stdout.toString().toLowerCase().contains('ffmpeg')) {
          print('Found working FFmpeg at: $ffmpegPath');
          _ffmpegPath = ffmpegPath;
          _isInitialized = true;
          return true;
        }
      } catch (e) {
        print('FFmpeg not found at $ffmpegPath: $e');
        continue;
      }
    }
    
    return false;
  }

  /// Check if FFmpeg is ready to use
  Future<bool> isFFmpegAvailable() async {
    final ffmpegPath = await getFFmpegPath();
    return ffmpegPath != null;
  }

  /// Get FFmpeg version information
  Future<String?> getFFmpegVersion() async {
    final ffmpegPath = await getFFmpegPath();
    if (ffmpegPath == null) return null;

    try {
      final result = await Process.run(ffmpegPath, ['-version']).timeout(const Duration(seconds: 10));
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        if (lines.isNotEmpty) {
          return lines.first.trim();
        }
      }
    } catch (e) {
      print('Error getting FFmpeg version: $e');
    }
    return null;
  }

  /// Get detailed FFmpeg information for debugging
  Future<Map<String, dynamic>> getFFmpegInfo() async {
    final info = <String, dynamic>{
      'isAvailable': false,
      'path': null,
      'version': null,
      'source': null,
      'error': null,
    };

    try {
      final isAvailable = await isFFmpegAvailable();
      info['isAvailable'] = isAvailable;
      
      if (isAvailable) {
        info['path'] = _ffmpegPath;
        info['version'] = await getFFmpegVersion();
        
        // Determine source
        if (_ffmpegPath?.contains('/opt/homebrew') == true) {
          info['source'] = 'Homebrew (Apple Silicon)';
        } else if (_ffmpegPath?.contains('/usr/local') == true) {
          info['source'] = 'Homebrew (Intel)';
        } else if (_ffmpegPath?.contains('tmp') == true || _ffmpegPath?.contains('ffmpeg_') == true) {
          info['source'] = 'Bundled (Extracted)';
        } else if (_ffmpegPath == 'ffmpeg') {
          info['source'] = 'System PATH';
        } else {
          info['source'] = 'System (${_ffmpegPath})';
        }
      }
    } catch (e) {
      info['error'] = e.toString();
    }

    return info;
  }
}