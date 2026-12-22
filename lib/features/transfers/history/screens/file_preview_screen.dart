import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/app_system_bars.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_type_utils.dart';
import 'package:zap/features/transfers/history/screens/file_preview_video_widget.dart';
import 'package:zap/features/transfers/history/screens/file_preview_audio_widget.dart';
import 'package:zap/features/transfers/history/screens/file_preview_image_widget.dart';
import 'package:zap/features/transfers/history/screens/file_preview_action_bar.dart';
import 'package:zap/features/transfers/history/models/history_peer_label.dart';
import 'package:zap/features/transfers/history/widgets/file_exists_builder.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppSystemBars.lightIcons,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
              child: Text(AppCopy.text('ui72a02209'),
                  style: TextStyle(color: Colors.white))),
        ),
      );
    }

    final currentItem = _items[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        // Light icons on black; the app-wide region resets them on the way back.
        systemOverlayStyle: AppSystemBars.lightIcons,
        elevation: 0,
        scrolledUnderElevation: 0,
        // Room for a two-line file name over the size and peer line.
        toolbarHeight: 72,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppTokens.space16),
          child: Center(
            child: AppIconButton(
              icon: LucideIcons.x,
              iconSize: 20,
              color: AppColorSchemes.dark.onSurface,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              onTap: () => Zap.back(),
            ),
          ),
        ),
        titleSpacing: AppTokens.space12,
        title: _PreviewTitle(
          currentItem: currentItem,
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
    return FileExistsBuilder(
      key: ValueKey(item.id),
      path: item.filePath,
      builder: (context, exists) {
        if (exists == null) return const SizedBox.expand();
        if (!exists) {
          return _ErrorPreviewState(message: AppCopy.text('uie3e47f'));
        }
        return _buildExistingPreview(item, item.filePath!);
      },
    );
  }

  Widget _buildExistingPreview(TransferHistoryTableData item, String path) {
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
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppTokens.r20),
          ),
          child: Icon(
            LucideIcons.file,
            color: AppColorSchemes.dark.onSurfaceVariant,
            size: 32,
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTokens.fontFamily,
            color: AppColorSchemes.dark.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PreviewTitle extends StatelessWidget {
  const _PreviewTitle({
    required this.currentItem,
  });

  final TransferHistoryTableData currentItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          currentItem.fileName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTokens.fontFamily,
            color: AppColorSchemes.dark.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '${FileSizeFormatter.format(currentItem.fileSize)} · '
          '${historyPeerLine(
            isSender: currentItem.isSender,
            peer: historyPeerLabel(currentItem.userOrDeviceName),
          )}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTokens.fontFamily,
            color: AppColorSchemes.dark.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
