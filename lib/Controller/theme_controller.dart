import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  final RxBool isDarkMode = false.obs;
  final RxString currentLocale = 'en'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('isDarkMode') ?? false;
    currentLocale.value = prefs.getString('locale') ?? 'en';

    // Apply locale
    final locale = _getLocale(currentLocale.value);
    Get.updateLocale(locale);
  }

  Future<void> toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> changeLanguage(String languageCode) async {
    currentLocale.value = languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', languageCode);

    final locale = _getLocale(languageCode);
    Get.updateLocale(locale);
  }

  Locale _getLocale(String code) {
    switch (code) {
      case 'fr':
        return const Locale('fr', 'FR');
      case 'ar':
        return const Locale('ar', 'SA');
      default:
        return const Locale('en', 'US');
    }
  }
}