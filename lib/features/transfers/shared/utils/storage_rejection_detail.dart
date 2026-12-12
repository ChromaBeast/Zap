import 'package:zap/l10n/app_copy.dart';

/// Explains why a receive destination was refused, naming the folder so the
/// next prompt makes clear what to change. [directory] may be a full path.
String storageRejectionDetail(String directory, {required bool writable}) {
  final trimmed = directory.replaceAll(RegExp(r'[\\/]+$'), '');
  final cut = trimmed.lastIndexOf(RegExp(r'[\\/]'));
  final folder = cut >= 0 ? trimmed.substring(cut + 1) : trimmed;
  final name = folder.isEmpty ? directory : folder;
  return AppCopy.text(
      writable ? 'uiStorageNoSpace' : 'uiStorageCannotSave', [name]);
}
