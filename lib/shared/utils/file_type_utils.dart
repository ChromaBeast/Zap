import 'dart:io';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/open_in_sheet.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';

class FileTypeUtils {
  FileTypeUtils._();

  static String getExtension(String fileName) {
    if (!fileName.contains('.')) return '';
    return fileName.split('.').last.toLowerCase();
  }

  static bool isImage(String fileName) {
    final ext = getExtension(fileName);
    return const {'jpg', 'jpeg', 'png', 'webp', 'bmp', 'heic'}.contains(ext);
  }

  static bool isVideo(String fileName) {
    final ext = getExtension(fileName);
    return const {'mp4', 'mkv', 'mov', 'avi', 'webm'}.contains(ext);
  }

  static bool isGif(String fileName) {
    return getExtension(fileName) == 'gif';
  }

  static bool isAudio(String fileName) {
    final ext = getExtension(fileName);
    return const {'mp3', 'wav', 'm4a', 'aac', 'flac'}.contains(ext);
  }

  static bool isMedia(String fileName) {
    return isImage(fileName) ||
        isVideo(fileName) ||
        isGif(fileName) ||
        isAudio(fileName);
  }

  static Future<void> handleTap(
      TransferHistoryTableData item, HistoryFeatureState controller) async {
    final path = item.filePath;
    final fileExists =
        path != null && path.isNotEmpty && await File(path).exists();

    if (fileExists) {
      if (isMedia(item.fileName)) {
        final mediaEntries = controller.filteredHistory.where((entry) {
          final p = entry.filePath;
          return p != null && p.isNotEmpty && isMedia(entry.fileName);
        }).toList();
        final present = await Future.wait(
            mediaEntries.map((entry) => File(entry.filePath!).exists()));
        final localMediaList = <TransferHistoryTableData>[
          for (var i = 0; i < mediaEntries.length; i++)
            if (present[i]) mediaEntries[i],
        ];

        Zap.toNamed(
          AppRoutes.filePreview,
          arguments: {
            'initialId': item.id,
            'items': localMediaList,
          },
        );
      } else {
        OpenInSheet.show(item, controller: controller);
      }
    } else {
      TransferProofSheet.showForEntry(item, controller);
    }
  }
}
