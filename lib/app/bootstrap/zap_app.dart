import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/app/bindings/initial_binding.dart';
import 'package:zap/app/routes/app_pages.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/app/theme/theme_controller.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';

class ZapApp extends StatelessWidget {
  final Bindings? initialBinding;

  const ZapApp({super.key, this.initialBinding});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (theme) => GetMaterialApp(
        title: 'Zap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: theme.activeDarkTheme,
        themeMode: theme.materialThemeMode,
        locale: Get.find<LocaleService>().locale.value,
        supportedLocales: Get.find<LocaleService>().supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialBinding: initialBinding ?? InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
      ),
    );
  }
}
