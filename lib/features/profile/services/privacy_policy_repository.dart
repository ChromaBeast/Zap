import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get_storage/get_storage.dart';
import 'package:zap/features/profile/services/privacy_policy_fallback.dart';

class PrivacyPolicyRepository {
  static const String remoteUrl = 'https://zap.sheershjaiswal.in/privacy.md';
  static const String cacheKey = 'privacy_policy_cached_md';
  static const String cacheTimeKey = 'privacy_policy_cached_at';

  static const Duration cacheTtl = Duration(hours: 12);

  final GetStorage _storage;
  final HttpClient Function() _clientFactory;

  PrivacyPolicyRepository({
    GetStorage? storage,
    HttpClient Function()? clientFactory,
  })  : _storage = storage ?? GetStorage(),
        _clientFactory = clientFactory ?? HttpClient.new;

  /// Returns whether the locally cached markdown is still fresh.
  bool isCacheFresh() {
    final cachedAtMs = _storage.read<int>(cacheTimeKey);
    if (cachedAtMs == null) return false;
    final cachedAt = DateTime.fromMillisecondsSinceEpoch(cachedAtMs);
    return DateTime.now().difference(cachedAt) < cacheTtl;
  }

  /// Returns locally cached markdown immediately, falling back to bundled fallback.
  String getLocalMarkdown() {
    final cached = _storage.read<String>(cacheKey);
    if (cached != null && cached.trim().isNotEmpty) {
      return cached;
    }
    return PrivacyPolicyFallback.markdown;
  }

  /// Fetches the latest markdown from the remote source.
  /// If successful, updates the local cache and returns the new content.
  /// If it fails (offline, timeout, etc.), returns the cached or fallback content.
  Future<String> fetchLatestMarkdown({
    Duration timeout = const Duration(seconds: 5),
    bool force = false,
  }) async {
    if (!force && isCacheFresh()) {
      return getLocalMarkdown();
    }
    try {
      final client = _clientFactory()..connectionTimeout = timeout;
      final request =
          await client.getUrl(Uri.parse(remoteUrl)).timeout(timeout);
      final response = await request.close().timeout(timeout);

      if (response.statusCode == HttpStatus.ok) {
        final body = await response.transform(utf8.decoder).join();
        if (body.trim().isNotEmpty) {
          await _storage.write(cacheKey, body);
          await _storage.write(
            cacheTimeKey,
            DateTime.now().millisecondsSinceEpoch,
          );
          return body;
        }
      }
    } catch (_) {
      // Network failed or offline - smoothly fallback to cached/bundled text.
    }
    return getLocalMarkdown();
  }
}
