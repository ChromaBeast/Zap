/// A scanned `zap://person?...` code: who the QR claims to identify.
///
/// The backend only accepts a friend request that carries a lookup token
/// from a search, so a link is resolved through the normal search path
/// using [searchQuery]. A link with only a [uid] cannot be searched.
class PersonLink {
  PersonLink({this.uid, this.handle, this.email, this.name});

  final String? uid;
  final String? handle;
  final String? email;
  final String? name;

  bool _consumed = false;

  /// What to type into Find people, or null when the code has no handle or
  /// email (the uid alone is not searchable).
  String? get searchQuery {
    final h = handle;
    if (h != null) return h.startsWith('@') ? h : '@$h';
    return email;
  }

  /// Returns true once; a link rides in [Zap.arguments], which outlives the
  /// screen that read it.
  bool take() {
    if (_consumed) return false;
    return _consumed = true;
  }

  static PersonLink? tryParse(String code) {
    final trimmed = code.trim();
    if (!trimmed.toLowerCase().startsWith('zap://person')) return null;
    final params = Uri.tryParse(trimmed)?.queryParameters;
    if (params == null) return null;
    String? pick(String key) {
      final v = params[key]?.trim();
      return v == null || v.isEmpty ? null : v;
    }

    final link = PersonLink(
      uid: pick('uid'),
      handle: pick('handle'),
      email: pick('email'),
      name: pick('name'),
    );
    final usable =
        link.uid != null || link.handle != null || link.email != null;
    return usable ? link : null;
  }
}
