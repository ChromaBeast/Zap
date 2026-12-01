class AssetDirectory {
  static const String logoTransparent = 'assets/icons/zap_logo_v2_mark.webp';

  static const String _avatarPrefix = 'assets/avatars/';

  /// Maps a stored avatar id to the bundled file.
  ///
  /// Profiles store ids such as `assets/avatars/avatar_cat.png`; older app
  /// versions bundle those PNGs, so the id must not change. This build
  /// bundles WebP versions instead, so the extension is swapped on load.
  static String bundledAvatar(String id) {
    if (id.startsWith(_avatarPrefix) && id.endsWith('.png')) {
      return '${id.substring(0, id.length - 4)}.webp';
    }
    return id;
  }
}
