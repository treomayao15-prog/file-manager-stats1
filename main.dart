import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

void main() {
  runApp(const FileManagerStatsApp());
}

class FileManagerStatsApp extends StatelessWidget {
  const FileManagerStatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quản lý file + thống kê',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class ManagedFile {
  final String name;
  final String path;
  final int size;
  final String extension;
  final String type;

  ManagedFile({
    required this.name,
    required this.path,
    required this.size,
    required this.extension,
    required this.type,
  });
}

class TypeStat {
  int count = 0;
  int size = 0;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<ManagedFile> files = [];

  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: false,
    );

    if (result == null) return;

    final newFiles = <ManagedFile>[];

    for (final f in result.files) {
      final filePath = f.path;
      if (filePath == null) continue;

      final ext = p.extension(filePath).replaceFirst('.', '').toLowerCase();
      final size = f.size > 0 ? f.size : await File(filePath).length();

      newFiles.add(
        ManagedFile(
          name: f.name,
          path: filePath,
          size: size,
          extension: ext.isEmpty ? 'không có' : ext,
          type: detectType(ext),
        ),
      );
    }

    setState(() {
      files.addAll(newFiles);
    });
  }

  static String detectType(String ext) {
    const images = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic'};
    const videos = {'mp4', 'mov', 'mkv', 'avi', 'webm', '3gp'};
    const audios = {'mp3', 'wav', 'm4a', 'aac', 'flac', 'ogg'};
    const docs = {'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv'};
    const archives = {'zip', 'rar', '7z', 'tar', 'gz'};

    if (images.contains(ext)) return 'Ảnh';
    if (videos.contains(ext)) return 'Video';
    if (audios.contains(ext)) return 'Âm thanh';
    if (docs.contains(ext)) return 'Tài liệu';
    if (archives.contains(ext)) return 'File nén';
    return 'Khác';
  }

  int get totalSize => files.fold(0, (sum, file) => sum + file.size);

  Map<String, TypeStat> get statsByType {
    final map = <String, TypeStat>{};
    for (final file in files) {
      final stat = map.putIfAbsent(file.type, () => TypeStat());
      stat.count++;
      stat.size += file.size;
    }
    return map;
  }

  String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(2)} GB';
  }

  void removeFile(int index) {
    setState(() {
      files.removeAt(index);
    });
  }

  void clearAll() {
    setState(() {
      files.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = statsByType;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý file + thống kê'),
        actions: [
          if (files.isNotEmpty)
            IconButton(
              tooltip: 'Xóa danh sách',
              onPressed: clearAll,
              icon: const Icon(Icons.delete_sweep),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: pickFiles,
        icon: const Icon(Icons.upload_file),
        label: const Text('Chọn file'),
      ),
      body: SafeArea(
        child: files.isEmpty
            ? const EmptyState()
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                children: [
                  SummaryCard(
                    totalFiles: files.length,
                    totalSize: formatSize(totalSize),
                  ),
                  const SizedBox(height: 12),
                  StatsCard(
                    stats: stats,
                    formatSize: formatSize,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Danh sách file',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ...files.asMap().entries.map((entry) {
                    final index = entry.key;
                    final file = entry.value;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(file.extension.length > 3 ? file.extension.substring(0, 3) : file.extension),
                        ),
                        title: Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('${file.type} • ${formatSize(file.size)}\n${file.path}'),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Xóa khỏi danh sách',
                          icon: const Icon(Icons.close),
                          onPressed: () => removeFile(index),
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 80, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'Chưa có file nào',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Bấm “Chọn file” để thêm file vào danh sách và xem thống kê.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final int totalFiles;
  final String totalSize;

  const SummaryCard({
    super.key,
    required this.totalFiles,
    required this.totalSize,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: InfoTile(
                title: 'Tổng file',
                value: '$totalFiles',
                icon: Icons.insert_drive_file,
              ),
            ),
            Expanded(
              child: InfoTile(
                title: 'Tổng dung lượng',
                value: totalSize,
                icon: Icons.storage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const InfoTile({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(title),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class StatsCard extends StatelessWidget {
  final Map<String, TypeStat> stats;
  final String Function(int bytes) formatSize;

  const StatsCard({
    super.key,
    required this.stats,
    required this.formatSize,
  });

  @override
  Widget build(BuildContext context) {
    final entries = stats.entries.toList()
      ..sort((a, b) => b.value.size.compareTo(a.value.size));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Thống kê theo loại', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(e.key)),
                    Text('${e.value.count} file • ${formatSize(e.value.size)}'),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
