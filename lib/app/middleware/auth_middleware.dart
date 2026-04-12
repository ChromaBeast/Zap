import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/app/routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService>();
    if (!authService.isReady) {
      return const RouteSettings(name: AppRoutes.root);
    }

    return authService.hasVerifiedSession
        ? null
        : const RouteSettings(name: AppRoutes.root);
  }
}
