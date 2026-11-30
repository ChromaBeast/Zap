import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Renders the true dynamic version from [PackageInfo] instead of hardcoded strings.
class AppVersionLabel extends StatelessWidget {
  final TextStyle? style;

  const AppVersionLabel({super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ??
        AppTokens.label.copyWith(
          color: AppTokens.tertiaryTextFor(context),
        );

    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version;
        final buildNumber = snapshot.data?.buildNumber;
        final text = (version != null && version.isNotEmpty)
            ? (buildNumber != null && buildNumber.isNotEmpty)
                ? 'Zap v$version+$buildNumber'
                : 'Zap v$version'
            : 'Zap';

        return Text(
          text,
          style: effectiveStyle,
          textAlign: TextAlign.center,
        );
      },
    );
  }
}
