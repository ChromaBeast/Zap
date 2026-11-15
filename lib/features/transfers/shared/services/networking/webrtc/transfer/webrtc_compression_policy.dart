import 'package:path/path.dart' as p;
import 'package:zap/shared/utils/compression_utils.dart';

import '../models/webrtc_transfer_models.dart';

/// Below this, gzip framing and the CPU cost outweigh the bytes saved.
const int webRtcCompressionMinBytes = 64 * 1024;

/// Text-like formats that reliably shrink: plain text, structured data, logs
/// and source code. Media and archives are already compressed and are never
/// worth a second pass.
const Set<String> _compressibleExtensions = {
  ...CompressionUtils.compressibleExtensions,
  '.text',
  '.tsv',
  '.ndjson',
  '.jsonl',
  '.geojson',
  '.ipynb',
  '.htm',
  '.xhtml',
  '.toml',
  '.ini',
  '.cfg',
  '.conf',
  '.properties',
  '.env',
  '.sql',
  '.srt',
  '.vtt',
  '.rtf',
  '.tex',
  '.rst',
  '.adoc',
  '.mjs',
  '.cjs',
  '.jsx',
  '.tsx',
  '.vue',
  '.svelte',
  '.scss',
  '.sass',
  '.less',
  '.py',
  '.rb',
  '.php',
  '.java',
  '.kt',
  '.kts',
  '.scala',
  '.groovy',
  '.gradle',
  '.swift',
  '.m',
  '.mm',
  '.c',
  '.h',
  '.cc',
  '.cpp',
  '.cxx',
  '.hpp',
  '.cs',
  '.go',
  '.rs',
  '.lua',
  '.pl',
  '.r',
  '.sh',
  '.bash',
  '.zsh',
  '.ps1',
  '.bat',
  '.cmd',
  '.proto',
  '.graphql',
  '.lock',
};

/// Whether to gzip-stream this file over WebRTC.
///
/// Never on a LAN-optimized connection or a route classified as local: the
/// link is faster than the compressor, so compressing would only slow it down.
/// Only to a peer that advertised `webRtcFeatureGzipStream`; older peers read
/// the legacy `compressed` flag differently and are never sent a stream.
bool webRtcShouldCompress({
  required String fileName,
  required int size,
  required WebRTCConnectionProfile profile,
  required WebRTCConnectionRoute route,
  required bool peerSupportsGzipStream,
}) {
  if (!peerSupportsGzipStream) return false;
  if (profile == WebRTCConnectionProfile.lanOptimized) return false;
  if (route == WebRTCConnectionRoute.localNetwork) return false;
  if (size <= webRtcCompressionMinBytes) return false;
  return _compressibleExtensions.contains(p.extension(fileName).toLowerCase());
}
