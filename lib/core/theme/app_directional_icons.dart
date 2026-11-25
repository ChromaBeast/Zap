import 'package:flutter/widgets.dart';

/// Lucide arrows and chevrons that mirror in right-to-left layouts.
///
/// Same glyphs as `AppDirectionalIcons.arrowLeft` etc. (flutter_lucide 1.x), with
/// `matchTextDirection` so Arabic shows back/forward pointing the right way.
abstract final class AppDirectionalIcons {
  static const _family = 'lucide';
  static const _package = 'flutter_lucide';

  static const IconData arrowLeft = IconData(0xe048,
      fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData arrowRight = IconData(0xe049,
      fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData chevronLeft = IconData(0xe06e,
      fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData chevronRight = IconData(0xe06f,
      fontFamily: _family, fontPackage: _package, matchTextDirection: true);
}
