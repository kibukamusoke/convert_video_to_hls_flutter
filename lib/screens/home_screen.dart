import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/drop_zone.dart';
import '../widgets/conversion_queue.dart';
import '../widgets/app_header.dart';
import '../widgets/ffmpeg_setup_dialog.dart';
import '../services/conversion_service.dart';
import '../services/ffmpeg_manager.dart';
import '../models/conversion_task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ConversionService _conversionService = ConversionService();
  final List<ConversionTask> _tasks = [];
  bool _isFFmpegReady = false;
  String? _ffmpegStatus;
  bool _hasShownSetupDialog = false;

  @override
  void initState() {
    super.initState();
    _conversionService.onTaskUpdate = _updateTask;
    _initializeFFmpeg();
  }

  Future<void> _initializeFFmpeg() async {
    setState(() {
      _ffmpegStatus = 'Checking FFmpeg...';
    });

    try {
      final isReady = await FFmpegManager.instance.isFFmpegAvailable();
      
      if (isReady) {
        final info = await FFmpegManager.instance.getFFmpegInfo();
        final version = info['version'] as String?;
        final source = info['source'] as String?;
        final path = info['path'] as String?;
        
        setState(() {
          _isFFmpegReady = true;
          _ffmpegStatus = 'FFmpeg ready: ${source ?? 'Unknown source'}';
        });
        
        print('FFmpeg detected:');
        print('  Path: $path');
        print('  Version: $version');
        print('  Source: $source');
      } else {
        setState(() {
          _isFFmpegReady = false;
          _ffmpegStatus = 'FFmpeg not available';
        });
      }

      // Show setup dialog if FFmpeg is not ready and we haven't shown it yet
      if (!isReady && !_hasShownSetupDialog && mounted) {
        _hasShownSetupDialog = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showFFmpegSetupDialog();
        });
      }
    } catch (e) {
      setState(() {
        _isFFmpegReady = false;
        _ffmpegStatus = 'FFmpeg error: ${e.toString()}';
      });

      print('FFmpeg initialization error: $e');

      if (!_hasShownSetupDialog && mounted) {
        _hasShownSetupDialog = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showFFmpegSetupDialog();
        });
      }
    }
  }

  Future<void> _showFFmpegSetupDialog() async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const FFmpegSetupDialog(),
    );

    if (shouldContinue == true) {
      // User chose to continue anyway, retry initialization
      await _initializeFFmpeg();
    }
  }

  Future<void> _showFFmpegDebugInfo() async {
    final info = await FFmpegManager.instance.getFFmpegInfo();
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('FFmpeg Debug Information'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDebugRow('Available', info['isAvailable'].toString()),
              _buildDebugRow('Path', info['path']?.toString() ?? 'Not found'),
              _buildDebugRow('Source', info['source']?.toString() ?? 'Unknown'),
              _buildDebugRow('Version', info['version']?.toString() ?? 'Unknown'),
              if (info['error'] != null)
                _buildDebugRow('Error', info['error'].toString()),
              
              const SizedBox(height: 16),
              const Text('Common FFmpeg Locations:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...[
                '/opt/homebrew/bin/ffmpeg (Apple Silicon Homebrew)',
                '/usr/local/bin/ffmpeg (Intel Homebrew)',
                '/usr/bin/ffmpeg (System)',
              ].map((path) => Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 4),
                child: Text(path, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializeFFmpeg();
            },
            child: const Text('Retry Detection'),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  void _addTask(ConversionTask task) {
    setState(() {
      _tasks.add(task);
    });
  }

  void _updateTask(ConversionTask updatedTask) {
    setState(() {
      final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
      }
    });
  }

  void _removeTask(String taskId) {
    setState(() {
      _tasks.removeWhere((task) => task.id == taskId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppHeader(),
          
          // FFmpeg Status Bar
          if (_ffmpegStatus != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              color: _isFFmpegReady 
                  ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
                  : Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
              child: Row(
                children: [
                  Icon(
                    _isFFmpegReady ? Icons.check_circle : Icons.error,
                    size: 16,
                    color: _isFFmpegReady 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _ffmpegStatus!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _isFFmpegReady 
                                ? Theme.of(context).colorScheme.onPrimaryContainer
                                : Theme.of(context).colorScheme.onErrorContainer,
                          ),
                    ),
                  ),
                  if (!_isFFmpegReady) ...[
                    TextButton(
                      onPressed: _initializeFFmpeg,
                      child: const Text('Retry'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _showFFmpegSetupDialog,
                      child: const Text('Setup'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _showFFmpegDebugInfo,
                      child: const Text('Debug'),
                    ),
                  ],
                ],
              ),
            ).animate().slideY(begin: -1, duration: 300.ms),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drop Zone
                  Expanded(
                    flex: 2,
                    child: DropZone(
                      isEnabled: _isFFmpegReady,
                      onFilesSelected: (files) async {
                        if (!_isFFmpegReady) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('FFmpeg is not ready. Please install FFmpeg first.'),
                              backgroundColor: Theme.of(context).colorScheme.error,
                              action: SnackBarAction(
                                label: 'Setup',
                                onPressed: _showFFmpegSetupDialog,
                              ),
                            ),
                          );
                          return;
                        }
                        
                        for (final file in files) {
                          final task = ConversionTask.fromFile(file);
                          _addTask(task);
                          await _conversionService.convertToHLS(task);
                        }
                      },
                    ).animate().fadeIn(duration: 600.ms).slideX(
                          begin: -0.2,
                          duration: 600.ms,
                          curve: Curves.easeOutCubic,
                        ),
                  ),
                  const SizedBox(width: 24),
                  // Conversion Queue
                  Expanded(
                    flex: 3,
                    child: ConversionQueue(
                      tasks: _tasks,
                      onRemoveTask: _removeTask,
                    ).animate().fadeIn(
                          duration: 600.ms,
                          delay: 200.ms,
                        ).slideX(
                          begin: 0.2,
                          duration: 600.ms,
                          curve: Curves.easeOutCubic,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}