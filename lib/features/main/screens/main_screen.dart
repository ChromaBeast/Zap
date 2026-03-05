import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/features/main/controllers/main_controller.dart';
import 'package:unishare_app/features/home/screens/home_screen.dart';
import 'package:unishare_app/features/friends/screens/friends_screen.dart';
import 'package:unishare_app/features/history/screens/history_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MainController controller = Get.find<MainController>();

    final List<Widget> pages = [
      const HomeScreen(),
      const FriendsScreen(),
      const HistoryScreen(),
    ];

    // GetBuilder wraps the full Scaffold so all child colors in NavigationBar
    // and Scaffold background respond instantly to theme changes.
    return GetBuilder<ThemeController>(
      builder: (_) => Scaffold(
        body: Obx(() => pages[controller.selectedIndex]),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Obx(
            () => NavigationBar(
              height: 70,
              elevation: 0,
              selectedIndex: controller.selectedIndex,
              onDestinationSelected: controller.changeIndex,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home, color: AppTheme.primaryColor),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.people_outline),
                  selectedIcon:
                      Icon(Icons.people, color: AppTheme.primaryColor),
                  label: 'Friends',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.history_outlined),
                  selectedIcon:
                      Icon(Icons.history, color: AppTheme.primaryColor),
                  label: 'History',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
