/// Builds the sender name shown in accept prompts.
///
/// Display names are user-controlled, so strip bidi/control characters,
/// collapse whitespace and cap the length. A short id suffix lets the
/// receiver tell apart two senders who picked the same name.
String sanitizeSenderLabel(
  String? name, {
  String? senderId,
  int maxLength = 40,
  String fallback = '',
}) {
  final cleaned = (name ?? '')
      .replaceAll(
        RegExp(r'[\u0000-\u001F\u007F-\u009F\u200B-\u200F\u202A-\u202E'
            r'\u2060-\u206F\uFEFF]'),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  var label = cleaned.runes.length > maxLength
      ? '${String.fromCharCodes(cleaned.runes.take(maxLength)).trimRight()}…'
      : cleaned;
  final id = senderId?.trim() ?? '';
  if (id.isNotEmpty) {
    final suffix = id.length > 5 ? id.substring(0, 5) : id;
    label = label.isEmpty ? '#$suffix' : '$label (#$suffix)';
  }
  return label.isEmpty ? fallback : label;
}
