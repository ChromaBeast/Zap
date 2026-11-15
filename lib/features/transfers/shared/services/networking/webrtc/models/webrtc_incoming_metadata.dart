import 'package:zap/shared/models/share_content_kind.dart';

class IncomingTransferMetadata {
  final ShareContentKind contentKind;
  final String fileName;
  final int size;
  final String? transferId;
  final bool compressed;
  final String? relativePath;
  final String? sha256;

  /// The digest arrives in `end` rather than here; see `webRtcFeatureTrailerHash`.
  final bool hashInEnd;

  /// `gzip` when the payload is a gzip stream inflated on arrival; [size] is
  /// still the original file size. Distinct from the legacy [compressed] flag,
  /// whose [size] is the compressed size and which is inflated only on save.
  final String? streamCompression;

  const IncomingTransferMetadata({
    required this.fileName,
    required this.size,
    required this.transferId,
    required this.compressed,
    this.relativePath,
    this.sha256,
    this.hashInEnd = false,
    this.streamCompression,
    this.contentKind = ShareContentKind.file,
  });

  factory IncomingTransferMetadata.fromMap(Map<String, dynamic> data) {
    final rawName = data['name'];
    final rawSize = data['size'];
    final rawTransferId = data['id'];
    final rawCompressed = data['compressed'];
    final rawRelativePath = data['relativePath'];
    final rawSha256 = data['sha256'];
    final rawStreamCompression = data['streamCompression'];

    if (rawName is! String || rawName.trim().isEmpty) {
      throw FormatException(
          'Incoming transfer metadata is missing a file name');
    }
    if (rawSize is! num || rawSize.toInt() < 0) {
      throw FormatException('Incoming transfer metadata has an invalid size');
    }
    if (rawTransferId != null &&
        (rawTransferId is! String || rawTransferId.trim().isEmpty)) {
      throw FormatException('Incoming transfer metadata has an invalid id');
    }
    if (rawRelativePath != null &&
        (rawRelativePath is! String || rawRelativePath.trim().isEmpty)) {
      throw FormatException(
          'Incoming transfer metadata has an invalid relativePath');
    }
    if (rawSha256 != null &&
        (rawSha256 is! String || rawSha256.trim().isEmpty)) {
      throw FormatException('Incoming transfer metadata has an invalid sha256');
    }
    if (rawStreamCompression != null && rawStreamCompression is! String) {
      throw FormatException(
          'Incoming transfer metadata has an invalid streamCompression');
    }
    if (rawCompressed != null && rawCompressed is! bool) {
      throw FormatException(
          'Incoming transfer metadata has an invalid compressed flag');
    }

    return IncomingTransferMetadata(
      contentKind: parseShareContentKind(data['contentKind']),
      fileName: rawName.trim(),
      size: rawSize.toInt(),
      transferId: rawTransferId as String?,
      compressed: rawCompressed == true,
      relativePath: rawRelativePath as String?,
      sha256: rawSha256 as String?,
      hashInEnd: data['hashInEnd'] == true,
      streamCompression: rawStreamCompression as String?,
    );
  }
}
