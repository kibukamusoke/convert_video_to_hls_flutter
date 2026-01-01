import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DropZone extends StatefulWidget {
  final Function(List<File>) onFilesSelected;
  final bool isEnabled;

  const DropZone({
    super.key,
    required this.onFilesSelected,
    this.isEnabled = true,
  });

  @override
  State<DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<DropZone> {
  bool _isDragOver = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = !widget.isEnabled;
    
    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDisabled
              ? Theme.of(context).colorScheme.outline.withOpacity(0.1)
              : _isDragOver
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline.withOpacity(0.3),
          width: _isDragOver ? 2 : 1,
        ),
        color: isDisabled
            ? Theme.of(context).colorScheme.surface.withOpacity(0.5)
            : _isDragOver
                ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
                : Theme.of(context).colorScheme.surface,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.isEnabled ? _selectFiles : null,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: (isDisabled 
                        ? Theme.of(context).colorScheme.outline.withOpacity(0.1)
                        : Theme.of(context).colorScheme.primary.withOpacity(0.1)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isDisabled ? Icons.cloud_off_rounded : Icons.cloud_upload_rounded,
                    size: 64,
                    color: isDisabled 
                        ? Theme.of(context).colorScheme.outline.withOpacity(0.5)
                        : Theme.of(context).colorScheme.primary,
                  ),
                ).animate(onPlay: widget.isEnabled ? (controller) => controller.repeat() : null)
                    .shimmer(duration: 2000.ms, color: Colors.white.withOpacity(0.3)),
                
                const SizedBox(height: 24),
                
                Text(
                  isDisabled ? 'Initializing...' : 'Drop video files here',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDisabled 
                            ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  isDisabled ? 'Please wait while FFmpeg loads' : 'or click to browse',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isDisabled 
                            ? Theme.of(context).colorScheme.onSurface.withOpacity(0.3)
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                ),
                
                const SizedBox(height: 24),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDisabled 
                        ? Theme.of(context).colorScheme.outline.withOpacity(0.1)
                        : Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Supports: MP4, AVI, MOV, MKV, WMV',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDisabled 
                              ? Theme.of(context).colorScheme.onSurface.withOpacity(0.3)
                              : Theme.of(context).colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDisabled 
                        ? Theme.of(context).colorScheme.outline.withOpacity(0.1)
                        : Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Converts to HLS with 480p, 720p & 1080p quality levels',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDisabled 
                              ? Theme.of(context).colorScheme.onSurface.withOpacity(0.3)
                              : Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                ElevatedButton.icon(
                  onPressed: widget.isEnabled ? _selectFiles : null,
                  icon: Icon(isDisabled ? Icons.hourglass_empty : Icons.folder_open_rounded),
                  label: Text(isDisabled ? 'Loading...' : 'Select Files'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final files = result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList();
        
        if (files.isNotEmpty) {
          widget.onFilesSelected(files);
          
          // Haptic feedback
          HapticFeedback.lightImpact();
          
          // Show success message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${files.length} file(s) added to conversion queue'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting files: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }
}