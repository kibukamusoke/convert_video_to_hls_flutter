import 'dart:io';
import 'dart:async';
import 'package:path/path.dart' as path;
import '../models/conversion_task.dart';
import 'ffmpeg_manager.dart';

class ConversionService {
  Function(ConversionTask)? onTaskUpdate;

  Future<bool> checkFFmpegInstallation() async {
    return await FFmpegManager.instance.isFFmpegAvailable();
  }

  Future<void> convertToHLS(ConversionTask task) async {
    final ffmpegPath = await FFmpegManager.instance.getFFmpegPath();
    
    if (ffmpegPath == null) {
      _updateTask(task.copyWith(
        status: ConversionStatus.failed,
        errorMessage: 'FFmpeg is not available. Please restart the application.',
      ));
      return;
    }

    _updateTask(task.copyWith(status: ConversionStatus.processing));

    try {
      final outputDir = path.dirname(task.outputPath);
      final baseName = path.basenameWithoutExtension(path.basename(task.inputPath));
      
      // Create output directory if it doesn't exist
      await Directory(outputDir).create(recursive: true);

      // First, probe the input file to check for audio streams
      final probeResult = await Process.run(ffmpegPath, [
        '-i', task.inputPath,
        '-hide_banner',
        '-f', 'null', '-'
      ]);
      
      final hasAudio = probeResult.stderr.toString().contains('Stream #0:1') || 
                      probeResult.stderr.toString().contains('Audio:');

      // Build FFmpeg command based on whether audio is present
      List<String> args;
      
      if (hasAudio) {
        // Command with audio streams
        args = [
          '-i', task.inputPath,
          
          // Video and audio streams - multiple quality levels
          '-map', '0:v', '-map', '0:v', '-map', '0:v', // Map video 3 times
          '-map', '0:a', '-map', '0:a', '-map', '0:a', // Map audio 3 times
          
          // Video encoding settings for each quality
          '-c:v:0', 'libx264', '-s:v:0', '854x480', '-b:v:0', '1000k', '-maxrate:v:0', '1200k', '-bufsize:v:0', '2000k',
          '-c:v:1', 'libx264', '-s:v:1', '1280x720', '-b:v:1', '2500k', '-maxrate:v:1', '3000k', '-bufsize:v:1', '5000k',
          '-c:v:2', 'libx264', '-s:v:2', '1920x1080', '-b:v:2', '5000k', '-maxrate:v:2', '6000k', '-bufsize:v:2', '10000k',
          
          // Audio encoding settings for each stream
          '-c:a:0', 'aac', '-b:a:0', '128k',
          '-c:a:1', 'aac', '-b:a:1', '128k', 
          '-c:a:2', 'aac', '-b:a:2', '128k',
          
          // HLS settings
          '-hls_time', '6',
          '-hls_list_size', '0',
          '-hls_flags', 'independent_segments',
          
          // Variant playlist settings with audio
          '-var_stream_map', 'v:0,a:0 v:1,a:1 v:2,a:2',
          '-master_pl_name', 'master.m3u8',
          '-hls_segment_filename', '$outputDir/${baseName}_%v_%03d.ts',
          
          '-f', 'hls',
          '$outputDir/${baseName}_%v.m3u8',
          '-y', // Overwrite output files
        ];
      } else {
        // Command for video-only files
        args = [
          '-i', task.inputPath,
          
          // Video streams only - multiple quality levels
          '-map', '0:v', '-map', '0:v', '-map', '0:v', // Map video 3 times
          
          // Video encoding settings for each quality
          '-c:v:0', 'libx264', '-s:v:0', '854x480', '-b:v:0', '1000k', '-maxrate:v:0', '1200k', '-bufsize:v:0', '2000k',
          '-c:v:1', 'libx264', '-s:v:1', '1280x720', '-b:v:1', '2500k', '-maxrate:v:1', '3000k', '-bufsize:v:1', '5000k',
          '-c:v:2', 'libx264', '-s:v:2', '1920x1080', '-b:v:2', '5000k', '-maxrate:v:2', '6000k', '-bufsize:v:2', '10000k',
          
          // HLS settings
          '-hls_time', '6',
          '-hls_list_size', '0',
          '-hls_flags', 'independent_segments',
          
          // Variant playlist settings for video-only
          '-var_stream_map', 'v:0 v:1 v:2',
          '-master_pl_name', 'master.m3u8',
          '-hls_segment_filename', '$outputDir/${baseName}_%v_%03d.ts',
          
          '-f', 'hls',
          '$outputDir/${baseName}_%v.m3u8',
          '-y', // Overwrite output files
        ];
      }

      final process = await Process.start(ffmpegPath, args);
      
      // Listen to stderr for progress information
      process.stderr.transform(const SystemEncoding().decoder).listen((data) {
        final progress = _parseProgress(data);
        if (progress > 0) {
          _updateTask(task.copyWith(progress: progress));
        }
      });

      final exitCode = await process.exitCode;

      if (exitCode == 0) {
        _updateTask(task.copyWith(
          status: ConversionStatus.completed,
          progress: 1.0,
          completedAt: DateTime.now(),
        ));
      } else {
        _updateTask(task.copyWith(
          status: ConversionStatus.failed,
          errorMessage: 'Conversion failed with exit code $exitCode',
        ));
      }
    } catch (e) {
      _updateTask(task.copyWith(
        status: ConversionStatus.failed,
        errorMessage: 'Error: ${e.toString()}',
      ));
    }
  }

  double _parseProgress(String ffmpegOutput) {
    // Parse FFmpeg progress from stderr output
    // This is a simplified version - FFmpeg progress parsing can be complex
    final timeRegex = RegExp(r'time=(\d{2}):(\d{2}):(\d{2})\.(\d{2})');
    final match = timeRegex.firstMatch(ffmpegOutput);
    
    if (match != null) {
      final hours = int.parse(match.group(1)!);
      final minutes = int.parse(match.group(2)!);
      final seconds = int.parse(match.group(3)!);
      final totalSeconds = hours * 3600 + minutes * 60 + seconds;
      
      // This is a rough estimate - in a real app, you'd need to know the total duration
      // For now, we'll just increment progress gradually
      return (totalSeconds % 100) / 100.0;
    }
    
    return 0.0;
  }

  void _updateTask(ConversionTask task) {
    onTaskUpdate?.call(task);
  }
}