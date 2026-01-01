import 'dart:io';

enum ConversionStatus {
  pending,
  processing,
  completed,
  failed,
}

class ConversionTask {
  final String id;
  final String inputPath;
  final String outputPath;
  final String fileName;
  final int fileSize;
  ConversionStatus status;
  double progress;
  String? errorMessage;
  DateTime createdAt;
  DateTime? completedAt;

  ConversionTask({
    required this.id,
    required this.inputPath,
    required this.outputPath,
    required this.fileName,
    required this.fileSize,
    this.status = ConversionStatus.pending,
    this.progress = 0.0,
    this.errorMessage,
    required this.createdAt,
    this.completedAt,
  });

  factory ConversionTask.fromFile(File file) {
    final fileName = file.path.split('/').last;
    final nameWithoutExtension = fileName.split('.').first;
    final outputPath = '${file.parent.path}/$nameWithoutExtension/master.m3u8';
    
    return ConversionTask(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      inputPath: file.path,
      outputPath: outputPath,
      fileName: fileName,
      fileSize: file.lengthSync(),
      createdAt: DateTime.now(),
    );
  }

  ConversionTask copyWith({
    ConversionStatus? status,
    double? progress,
    String? errorMessage,
    DateTime? completedAt,
  }) {
    return ConversionTask(
      id: id,
      inputPath: inputPath,
      outputPath: outputPath,
      fileName: fileName,
      fileSize: fileSize,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  String get formattedFileSize {
    if (fileSize < 1024) return '${fileSize}B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    if (fileSize < 1024 * 1024 * 1024) return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  Duration get processingTime {
    if (completedAt == null) return Duration.zero;
    return completedAt!.difference(createdAt);
  }

  List<String> get qualityLevels => ['480p', '720p', '1080p'];
  
  String get outputDescription {
    if (status == ConversionStatus.completed) {
      return 'HLS with ${qualityLevels.length} quality levels (${qualityLevels.join(', ')})';
    }
    return 'Converting to HLS with adaptive bitrate streaming';
  }
}