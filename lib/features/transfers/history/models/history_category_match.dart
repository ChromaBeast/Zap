import 'package:zap/features/transfers/history/models/history_filter_models.dart';

const _imageExtensions = {'jpg', 'jpeg', 'png', 'webp', 'bmp', 'heic', 'gif'};
const _videoExtensions = {'mp4', 'mkv', 'mov', 'avi', 'webm'};
const _audioExtensions = {'mp3', 'wav', 'm4a', 'aac', 'flac'};
const _documentExtensions = {
  'pdf',
  'doc',
  'docx',
  'txt',
  'csv',
  'xls',
  'xlsx',
  'ppt',
  'pptx',
  'md',
};
const _archiveExtensions = {'zip', 'rar', '7z', 'tar', 'gz'};

/// Whether a history entry's file name belongs to a filter category.
bool historyCategoryMatches(String fileName, HistoryCategory category) {
  if (category == HistoryCategory.all) return true;
  final ext =
      fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
  return switch (category) {
    HistoryCategory.all => true,
    HistoryCategory.images => _imageExtensions.contains(ext),
    HistoryCategory.videos => _videoExtensions.contains(ext),
    HistoryCategory.audio => _audioExtensions.contains(ext),
    HistoryCategory.documents => _documentExtensions.contains(ext),
    HistoryCategory.archives => _archiveExtensions.contains(ext),
  };
}
