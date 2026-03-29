import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/bindings/initial_binding.dart';
import 'package:unishare_app/app/routes/app_pages.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';

class UniShareApp extends StatelessWidget {
  final Bindings? initialBinding;

  const UniShareApp({super.key, this.initialBinding});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (theme) => GetMaterialApp(
        title: 'UniShare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: theme.activeDarkTheme,
        themeMode: theme.materialThemeMode,
        initialBinding: initialBinding ?? InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
      ),
    );
  }
}
