import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/conversion_task.dart';

class TaskCard extends StatelessWidget {
  final ConversionTask task;
  final VoidCallback onRemove;

  const TaskCard({
    super.key,
    required this.task,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: _getBackgroundColor(context),
        border: Border.all(
          color: _getBorderColor(context),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildStatusIcon(context),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.fileName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Text(
                          task.formattedFileSize,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '480p • 720p • 1080p',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _buildActionButton(context),
            ],
          ),
          
          if (task.status == ConversionStatus.processing) ...[
            const SizedBox(height: 12),
            _buildProgressBar(context),
          ],
          
          if (task.status == ConversionStatus.failed && task.errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          if (task.status == ConversionStatus.completed) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  'Completed in ${_formatDuration(task.processingTime)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _copyOutputPath(context),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Path'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context) {
    switch (task.status) {
      case ConversionStatus.pending:
        return Icon(
          Icons.schedule_rounded,
          color: Theme.of(context).colorScheme.outline,
          size: 20,
        );
      case ConversionStatus.processing:
        return SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ).animate(onPlay: (controller) => controller.repeat())
            .rotate(duration: 1000.ms);
      case ConversionStatus.completed:
        return Icon(
          Icons.check_circle_rounded,
          color: Theme.of(context).colorScheme.primary,
          size: 20,
        ).animate().scale(begin: const Offset(0.5, 0.5), duration: 300.ms, curve: Curves.elasticOut);
      case ConversionStatus.failed:
        return Icon(
          Icons.error_rounded,
          color: Theme.of(context).colorScheme.error,
          size: 20,
        ).animate().shake(duration: 500.ms);
    }
  }

  Widget _buildActionButton(BuildContext context) {
    return IconButton(
      onPressed: onRemove,
      icon: const Icon(Icons.close_rounded),
      iconSize: 20,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.errorContainer.withOpacity(0.5),
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Converting to HLS (3 quality levels)...',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            Text(
              '${(task.progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: task.progress,
          backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ).animate().scaleX(begin: 0, duration: 300.ms),
      ],
    );
  }

  Color _getBackgroundColor(BuildContext context) {
    switch (task.status) {
      case ConversionStatus.pending:
        return Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3);
      case ConversionStatus.processing:
        return Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3);
      case ConversionStatus.completed:
        return Theme.of(context).colorScheme.primaryContainer.withOpacity(0.2);
      case ConversionStatus.failed:
        return Theme.of(context).colorScheme.errorContainer.withOpacity(0.2);
    }
  }

  Color _getBorderColor(BuildContext context) {
    switch (task.status) {
      case ConversionStatus.pending:
        return Theme.of(context).colorScheme.outline.withOpacity(0.2);
      case ConversionStatus.processing:
        return Theme.of(context).colorScheme.primary.withOpacity(0.3);
      case ConversionStatus.completed:
        return Theme.of(context).colorScheme.primary.withOpacity(0.2);
      case ConversionStatus.failed:
        return Theme.of(context).colorScheme.error.withOpacity(0.3);
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    }
    return '${duration.inSeconds}s';
  }

  void _copyOutputPath(BuildContext context) {
    Clipboard.setData(ClipboardData(text: task.outputPath));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Output path copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}