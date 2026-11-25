final _deviceIdPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// The peer shown in a history row. Older writers stored a raw device id
/// when no display name was known; map it to one of the user's own device
/// names, and hide ids that cannot be resolved instead of printing a UUID.
String historyPeerLabel(
  String raw, {
  Iterable<({String id, String name})> devices = const [],
}) {
  final value = raw.trim();
  if (value.isEmpty) return '';
  final lower = value.toLowerCase();
  for (final device in devices) {
    if (device.id.toLowerCase() == lower && device.name.trim().isNotEmpty) {
      return device.name.trim();
    }
  }
  return _deviceIdPattern.hasMatch(value) ? '' : value;
}
