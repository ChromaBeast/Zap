enum TransferSendMode {
  auto,
  local,
  remote;

  String get label => switch (this) {
        auto => 'Auto',
        local => 'Local',
        remote => 'Remote',
      };

  String get description => switch (this) {
        auto => 'Prefer a local connection, otherwise use the internet.',
        local => 'Use the same Wi-Fi or hotspot. No internet fallback.',
        remote => 'Use an internet connection to reach another device.',
      };
}
