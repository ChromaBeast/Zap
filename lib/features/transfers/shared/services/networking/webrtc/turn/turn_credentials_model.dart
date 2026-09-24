class TurnCredentials {
  TurnCredentials({
    required this.username,
    required this.credential,
    required this.expiresAt,
    required this.urls,
  });

  factory TurnCredentials.fromCallableData(
    dynamic data, {
    required DateTime now,
  }) {
    if (data is! Map) {
      throw const FormatException('TURN credentials response must be a map');
    }

    final username = data['username']?.toString().trim() ?? '';
    final credential = data['credential']?.toString().trim() ?? '';
    final expiresAtRaw = data['expiresAt'];
    final expiresAtMillis = expiresAtRaw is num ? expiresAtRaw.toInt() : null;

    if (username.isEmpty || credential.isEmpty || expiresAtMillis == null) {
      throw const FormatException('TURN credentials response is incomplete');
    }

    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiresAtMillis);
    if (!expiresAt.isAfter(now)) {
      throw const FormatException('TURN credentials are already expired');
    }

    final urlsRaw = data['urls'];
    final urls = <String>[];
    if (urlsRaw is List) {
      for (final url in urlsRaw) {
        if (url is String && url.trim().isNotEmpty) {
          urls.add(url.trim());
        }
      }
    }

    return TurnCredentials(
      username: username,
      credential: credential,
      expiresAt: expiresAt,
      urls: urls,
    );
  }

  factory TurnCredentials.fromMap(Map<dynamic, dynamic> map) {
    return TurnCredentials(
      username: map['username']?.toString() ?? '',
      credential: map['credential']?.toString() ?? '',
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (map['expiresAt'] as num?)?.toInt() ?? 0,
      ),
      urls: (map['urls'] as List?)?.map((e) => e.toString()).toList() ??
          const <String>[],
    );
  }

  Map<String, dynamic> toMap() => {
        'username': username,
        'credential': credential,
        'expiresAt': expiresAt.millisecondsSinceEpoch,
        'urls': urls,
      };

  static const Duration expirySkew = Duration(seconds: 60);

  final String username;
  final String credential;
  final DateTime expiresAt;
  final List<String> urls;

  bool needsRefreshAt(
    DateTime now, {
    Duration refreshWindow = expirySkew,
  }) =>
      now.add(refreshWindow).isAfter(expiresAt);

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);
}
