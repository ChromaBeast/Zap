import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/app/providers/app_router.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_theme.dart';

class ZapApp extends ConsumerWidget {
  const ZapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(coreServicesProvider);
    final router = ref.watch(appRouterProvider);
    final theme = ref.watch(themeSettingsProvider);
    final localeService = ref.watch(localeServiceProvider);
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => MaterialApp.router(
        title: 'Zap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: theme.activeDarkTheme,
        themeMode: theme.materialThemeMode,
        locale: localeService.locale.value,
        supportedLocales: localeService.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    );
  }
}
