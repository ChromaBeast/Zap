/// ICE server entries for the STUN and TURN addresses a user typed in.
///
/// A custom TURN server gets only the credentials written into its own
/// address (`turns:name:secret@relay.example.com:5349`), never the app's
/// own relay credentials, which would otherwise be handed to whoever runs it.
List<Map<String, dynamic>> customIceServers(List<String> urls) {
  final servers = <Map<String, dynamic>>[];
  for (final url in urls) {
    if (url.startsWith('stun:')) {
      servers.add({'urls': url});
      continue;
    }
    final scheme = url.startsWith('turns:')
        ? 'turns:'
        : url.startsWith('turn:')
            ? 'turn:'
            : null;
    if (scheme == null) continue;
    final rest = url.substring(scheme.length);
    final at = rest.lastIndexOf('@');
    if (at < 0) {
      servers.add({'urls': url});
      continue;
    }
    final userInfo = rest.substring(0, at);
    final colon = userInfo.indexOf(':');
    final username = colon < 0 ? userInfo : userInfo.substring(0, colon);
    final credential = colon < 0 ? '' : userInfo.substring(colon + 1);
    servers.add({
      'urls': '$scheme${rest.substring(at + 1)}',
      if (username.isNotEmpty) 'username': Uri.decodeComponent(username),
      if (credential.isNotEmpty) 'credential': Uri.decodeComponent(credential),
    });
  }
  return servers;
}
