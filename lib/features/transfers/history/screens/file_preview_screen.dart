import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_type_utils.dart';
import 'package:zap/features/transfers/history/screens/file_preview_video_widget.dart';
import 'package:zap/features/transfers/history/screens/file_preview_audio_widget.dart';
import 'package:zap/features/transfers/history/screens/file_preview_image_widget.dart';
import 'package:zap/features/transfers/history/screens/file_preview_action_bar.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/widgets.dart';

class FilePreviewScreen extends StatefulWidget {
  const FilePreviewScreen({super.key});

  @override
  State<FilePreviewScreen> createState() => _FilePreviewScreenState();
}

class _FilePreviewScreenState extends State<FilePreviewScreen> {
  late PageController _pageController;
  late List<TransferHistoryTableData> _items;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final args = Zap.arguments;
    if (args is Map) {
      _items = args['items'] as List<TransferHistoryTableData>;
      final initialId = args['initialId'] as String;
      _currentIndex = _items.indexWhere((item) => item.id == initialId);
      if (_currentIndex == -1) _currentIndex = 0;
    } else if (args is TransferHistoryTableData) {
      _items = [args];
      _currentIndex = 0;
    } else {
      _items = [];
      _currentIndex = 0;
    }
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
            child: Text(AppCopy.text('ui72a02209'),
                style: TextStyle(color: Colors.white))),
      );
    }

    final currentItem = _items[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: AppIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          backgroundColor: Colors.transparent,
          onTap: () => Zap.back(),
        ),
        title: Text(
          currentItem.fileName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _items.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final item = _items[index];
                return Hero(
                  tag: 'history_media_${item.id}',
                  child: _buildPreviewBody(item),
                );
              },
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: FilePreviewActionBar(item: currentItem),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewBody(TransferHistoryTableData item) {
    final path = item.filePath;
    final hasFile = path != null && path.isNotEmpty && File(path).existsSync();
    if (!hasFile) {
      return _ErrorPreviewState(message: AppCopy.text('uie3e47f'));
    }

    if (FileTypeUtils.isImage(item.fileName) ||
        FileTypeUtils.isGif(item.fileName)) {
      return FilePreviewImageWidget(filePath: path);
    } else if (FileTypeUtils.isVideo(item.fileName)) {
      return FilePreviewVideoWidget(filePath: path);
    } else if (FileTypeUtils.isAudio(item.fileName)) {
      return FilePreviewAudioWidget(filePath: path);
    }

    return _ErrorPreviewState(message: AppCopy.text('uiff50eb3'));
  }
}

class _ErrorPreviewState extends StatelessWidget {
  final String message;

  const _ErrorPreviewState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.insert_drive_file_outlined,
          color: Colors.white54,
          size: 64,
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
