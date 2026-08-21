/// Strongly typed result for user profile & account data exports.
class UserDataExportResult {
  final String? createdAt;
  final String? generatedAt;
  final String? timestamp;
  final Map<String, dynamic> raw;

  const UserDataExportResult({
    this.createdAt,
    this.generatedAt,
    this.timestamp,
    this.raw = const <String, dynamic>{},
  });

  factory UserDataExportResult.fromMap(Map<String, dynamic> map) {
    return UserDataExportResult(
      createdAt: map['createdAt']?.toString(),
      generatedAt: map['generatedAt']?.toString(),
      timestamp: map['timestamp']?.toString(),
      raw: map,
    );
  }

  String? get formattedTimeLabel {
    final rawTime = createdAt ?? generatedAt ?? timestamp;
    if (rawTime == null) return 'recently';
    final parsed = DateTime.tryParse(rawTime);
    if (parsed == null) return rawTime;
    return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  }
}
