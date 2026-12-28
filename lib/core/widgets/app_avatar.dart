import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Initials sit on the neutral raised fill in body ink, so people read in
/// the same calm tone and colour stays for the accent and status.
Color _initialsTintFor(BuildContext context) => AppTokens.elevatedFor(context);

Color _initialsInkFor(BuildContext context) => AppTokens.textFor(context);

/// Up to two initials ("Sanya Joshi" → "SJ", "aditi@x" → "A"), counted in
/// user-perceived characters so an emoji or an Indic letter stays whole.
/// Empty for a blank name, so [AppAvatar] shows its person icon instead.
String avatarInitials(String label) {
  final words = label
      .trim()
      .split(RegExp(r'[\s._@-]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '';
  if (words.length == 1 || label.contains('@')) {
    return words.first.characters.first.toUpperCase();
  }
  return (words[0].characters.first + words[1].characters.first).toUpperCase();
}

final _photoHost = RegExp(r'^lh\d+\.googleusercontent\.com$');

/// [url] when it is safe to load, else null: a bundled asset, or an account
/// photo on Google's image servers. Friends choose their own photo link, and
/// loading one from any other host would tell its owner this device's address.
/// Only the numbered hosts qualify; other googleusercontent.com names can
/// point at machines that customers rent. Keep in step with `photoAllowed`
/// in firestore.rules.
String? trustedAvatarUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('assets/')) return url;
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
    return null;
  }
  return _photoHost.hasMatch(uri.host.toLowerCase()) ? url : null;
}

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final Color? statusColor;
  final IconData? fallbackIcon;

  /// When provided, used as the avatar background (initials render white).
  /// When null and [imageUrl] is also null, the neutral raised fill is used.
  final Color? bgColor;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 48,
    this.statusColor,
    this.fallbackIcon,
    this.bgColor,
  });

  /// Avatar background choices, keyed by the `bg` name stored in avatar URIs.
  /// The profile editor offers exactly these, in this order.
  static const Map<String, Color> palette = {
    'purple': AppTokens.signalPurple,
    'blue': AppTokens.signalBlue,
    'green': AppTokens.signalGreen,
    'amber': AppTokens.signalAmber,
    'rose': AppTokens.signalRose,
    'dark': Color(0xFF374151),
  };

  Color _getBgColor(BuildContext context, String? bg) =>
      palette[bg?.toLowerCase()] ?? AppTokens.elevatedFor(context);

  @override
  Widget build(BuildContext context) {
    final imageUrl = trustedAvatarUrl(this.imageUrl);
    final isAsset = imageUrl?.startsWith('assets/') == true;

    Color resolvedBg;
    if (bgColor != null) {
      resolvedBg = bgColor!;
    } else if (isAsset) {
      final uri = Uri.tryParse(imageUrl!);
      final bgParam = uri?.queryParameters['bg'];
      resolvedBg = _getBgColor(context, bgParam);
    } else if (imageUrl == null) {
      resolvedBg = _initialsTintFor(context);
    } else {
      resolvedBg = AppTokens.elevatedFor(context);
    }

    final avatarContainer = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolvedBg,
        shape: BoxShape.circle,
      ),
      child: _avatarChild(context, imageUrl),
    );

    if (statusColor == null) return avatarContainer;

    final badgeSize = (size * 0.275).clamp(9.0, 22.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatarContainer,
        PositionedDirectional(
          bottom: 0,
          end: 0,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTokens.cardFor(context),
                width: size >= 64 ? 3 : 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _avatarChild(BuildContext context, String? imageUrl) {
    if (imageUrl != null) {
      final isAsset = imageUrl.startsWith('assets/');
      if (isAsset) {
        final uri = Uri.tryParse(imageUrl);
        final path = uri?.path ?? imageUrl;
        return Padding(
          padding: EdgeInsets.all(size * 0.12),
          child: Image.asset(
            AssetDirectory.bundledAvatar(path),
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                _buildFallback(context),
          ),
        );
      }

      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, url) => _buildFallback(context),
          errorWidget: (context, url, error) => _buildFallback(context),
        ),
      );
    }
    if (initials != null && initials!.isNotEmpty) {
      return Center(
        child: Text(
          initials!.toUpperCase(),
          style: AppTokens.label.copyWith(
            color: bgColor != null ? Colors.white : _initialsInkFor(context),
            fontSize: size * 0.375,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
            height: 1,
          ),
        ),
      );
    }
    return _buildFallback(context);
  }

  Widget _buildFallback(BuildContext context) {
    return Center(
      child: Icon(
        fallbackIcon ?? LucideIcons.user,
        size: size * 0.5,
        color: bgColor != null ? Colors.white70 : _initialsInkFor(context),
      ),
    );
  }
}
