import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/auth_controller.dart';
import '../../Controller/theme_controller.dart';
import '../../config/app_colors.dart';
import '../../config/role_themes.dart';

class ProfileView extends GetView<AuthController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    final user = controller.currentUser.value;
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final roleTheme = RoleThemes.getThemeForRole(
        user.roles.isNotEmpty ? user.roles.first : 'ROLE_DEMANDEUR'
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('profile'.tr),
        backgroundColor: roleTheme.primary,
      ),
      body:  SingleChildScrollView(
          child: Column(
            children: [
              // Profile Header
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: roleTheme.gradient,
                ),
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: roleTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.username,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: user.roles.map((role) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: Text(
                            role.replaceAll('ROLE_', ''),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // Profile Info
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Account Information',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _InfoCard(
                      icon: Icons.person_outline,
                      label: 'username'.tr,
                      value: user.username,
                    ),
                    const SizedBox(height: 12),

                    _InfoCard(
                      icon: Icons.email_outlined,
                      label: 'email'.tr,
                      value: user.email,
                    ),
                    const SizedBox(height: 12),

                    _InfoCard(
                      icon: Icons.badge_outlined,
                      label: 'Role',
                      value: user.roles.join(', ').replaceAll('ROLE_', ''),
                    ),

                    const SizedBox(height: 32),
                    Text(
                      'Preferences',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Card(
                      child: ListTile(
                        leading: Obx(() => Icon(
                          themeController.isDarkMode.value
                              ? Icons.dark_mode
                              : Icons.light_mode,
                        )),
                        title: Text('theme'.tr),
                        trailing: Obx(() => Switch(
                          value: themeController.isDarkMode.value,
                          onChanged: (_) => themeController.toggleTheme(),
                          activeColor: roleTheme.primary,
                        )),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.language),
                        title: Text('language'.tr),
                        trailing: Obx(() => DropdownButton<String>(
                          value: themeController.currentLocale.value,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 'en', child: Text('English')),
                            DropdownMenuItem(value: 'fr', child: Text('Français')),
                            DropdownMenuItem(value: 'ar', child: Text('العربية')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              themeController.changeLanguage(value);
                            }
                          },
                        )),
                      ),
                    ),

                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: controller.logout,
                        icon: const Icon(Icons.logout),
                        label: Text('logout'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}