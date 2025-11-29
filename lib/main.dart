import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pfe/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Controller/theme_controller.dart';
import 'config/app_theme.dart';
import 'config/role_themes.dart';
import 'utils/app_translations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Default to demandeur theme for login/splash
      final primaryColor = RoleThemes.demandeur.primary;

      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'VM Management',

        // Translations
        translations: AppTranslations(),
        locale: themeController.currentLocale.value == 'en'
            ? const Locale('en', 'US')
            : themeController.currentLocale.value == 'fr'
            ? const Locale('fr', 'FR')
            : const Locale('ar', 'SA'),
        fallbackLocale: const Locale('en', 'US'),

        // Themes
        theme: AppTheme.getLightTheme(primaryColor),
        darkTheme: AppTheme.getDarkTheme(primaryColor),
        themeMode: themeController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,

        // Routes
        initialRoute: AppRoutes.splash,
        getPages: AppRoutes.routes,
      );
    });
  }
}