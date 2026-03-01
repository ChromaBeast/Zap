import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

class ThemeToggleTile extends StatefulWidget {
  const ThemeToggleTile({super.key});

  @override
  State<ThemeToggleTile> createState() => _ThemeToggleTileState();
}

class _ThemeToggleTileState extends State<ThemeToggleTile> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        secondary: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.iconBackgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Get.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          'Dark Mode',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          'Toggle app theme',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
        value: Get.isDarkMode,
        onChanged: (value) {
          Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
          setState(() {});
        },
        activeThumbColor: AppTheme.primaryColor,
      ),
    );
  }
}
