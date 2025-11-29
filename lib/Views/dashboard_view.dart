import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pfe/utils/AppText.dart';
import '../Controller/auth_controller.dart';
import '../Controller/notification_controller.dart';
import '../Controller/theme_controller.dart';
import '../config/app_colors.dart';
import '../config/role_themes.dart';

class DashboardView extends GetView<AuthController> {
  const DashboardView({super.key});
  String _getRoleDisplayName(String role) {
    switch (role.toUpperCase()) {
      case 'ROLE_DEMANDEUR':
        return 'Demandeur';
      case 'ROLE_EQUIPECLOUD':
        return 'Cloud Team';
      case 'ROLE_EQUIPESUPPORT':
        return 'Support Team';
      case 'ROLE_ADMIN':
        return 'Admin';
      default:
      // Remove 'ROLE_' prefix and capitalize
        final cleanRole = role.startsWith('ROLE_') ? role.substring(5) : role;
        return cleanRole.substring(0, 1).toUpperCase() +
            cleanRole.substring(1).toLowerCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    Get.put(NotificationController());
    final themeController = Get.put(ThemeController());

    return Obx(() {
      final user = controller.currentUser.value;
      final roleTheme = user != null && user.roles.isNotEmpty
          ? RoleThemes.getThemeForRole(user.roles.first)
          : RoleThemes.demandeur;

      return Scaffold(
        appBar: AppBar(
          backgroundColor: roleTheme.primary,
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                //decoration: BoxDecoration(
                //                   color: Colors.white.withOpacity(0.2),
                //                   borderRadius: BorderRadius.circular(8),
                //                 ),
                //                 child: const Center(
                //                   child: Text(
                //                     'VM',
                //                     style: TextStyle(
                //                       fontWeight: FontWeight.bold,
                //                       fontSize: 18,
                //                       color: Colors.white,
                //                     ),
                //                   ),
                //                 ),
                child:   Image.asset(
                  'assets/ooredoologo.png',
                  height: 40,
                  width: 40,
                ),
              ),
              const SizedBox(width: 12),
              AppText('VM Management Portal', translate: false),
            ],
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () => Get.toNamed('/notifications'),
                ),
                GetX<NotificationController>(
                  builder: (notifController) {
                    if (notifController.unreadCount.value > 0) {
                      return Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          child: Text(
                            '${notifController.unreadCount.value}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ],
            ),
            _buildModernUserMenu(user, roleTheme, themeController),
            const SizedBox(width: 16),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(constraints.maxWidth > 800 ? 32 : 16),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AppText(
                                  'welcome',
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  ', ${user?.username ?? 'User'}!',
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                AppText(
                                  'manage_cloud',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user != null && user.roles.isNotEmpty
                                      ? _getRoleDisplayName(user.roles.first)
                                      : '',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: roleTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                AppText(
                                  ' portal',
                                  translate: false,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        _buildQuickActionsGrid(constraints, controller, roleTheme),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildModernUserMenu(dynamic user, RoleTheme roleTheme, ThemeController themeController) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: themeController.isDarkMode.value ? const Color(0xFF2a2a2a) : const Color(0xFFF5F5F5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.account_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              user?.username ?? 'User',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, color: Colors.white, size: 20),
          ],
        ),
      ),
      itemBuilder: (context) => [
        // User Info Header
        PopupMenuItem(
          enabled: false,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user?.username ?? 'User',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(height: 1),

        // Profile
        PopupMenuItem<String>(
          value: 'profile',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: roleTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.person, size: 20, color: roleTheme.primary),
              ),
              const SizedBox(width: 12),
              AppText(
                'profile',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),

        // Theme Toggle
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: roleTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Obx(() => Icon(
                      themeController.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
                      size: 20,
                      color: roleTheme.primary,
                    )),
                  ),
                  const SizedBox(width: 12),
                  AppText(
                    'theme',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              Obx(() => Switch(
                value: themeController.isDarkMode.value,
                onChanged: (_) => themeController.toggleTheme(),
                activeColor: roleTheme.primary,
              )),
            ],
          ),
        ),

        // Language
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: roleTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.language, size: 20, color: roleTheme.primary),
                  ),
                  const SizedBox(width: 12),
                  AppText(
                    'language',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              Obx(() => DropdownButton<String>(
                value: themeController.currentLocale.value,
                underline: const SizedBox(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: roleTheme.primary,
                ),
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('EN')),
                  DropdownMenuItem(value: 'fr', child: Text('FR')),
                  DropdownMenuItem(value: 'ar', child: Text('AR')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    themeController.changeLanguage(value);
                  }
                },
              )),
            ],
          ),
        ),

        const PopupMenuDivider(height: 1),

        // Logout
        PopupMenuItem<String>(
          value: 'logout',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.logout, size: 20, color: AppColors.error),
              ),
              const SizedBox(width: 12),
              AppText(
                'logout',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'profile':
            Get.toNamed('/profile');
            break;
          case 'logout':
            controller.logout();
            break;
        }
      },
    );
  }

  Widget _buildQuickActionsGrid(BoxConstraints constraints, AuthController controller, RoleTheme roleTheme) {
    int columns = constraints.maxWidth > 1200 ? 4 : (constraints.maxWidth > 800 ? 3 : 2);
    if (constraints.maxWidth < 600) columns = 1;

    final actions = _buildQuickActions(controller, roleTheme);

    if (actions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.info_outline, size: 48, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              Text(
                'No actions available',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: columns,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: actions,
    );
  }

  List<Widget> _buildQuickActions(AuthController controller, RoleTheme roleTheme) {
    final actions = <Widget>[];
    final user = controller.currentUser.value;

    if (user == null) return actions;

    // ALL ROLES CAN CREATE NEW REQUESTS
    actions.add(
      _ActionButton(
        icon: Icons.add,
        title: 'new_request'.tr,
        subtitle: 'Create VM request',
        color: roleTheme.primary,
        onTap: () => Get.toNamed('/demandeur/create'),
      ),
    );

    // ALL ROLES CAN VIEW THEIR REQUESTS
    actions.add(
      _ActionButton(
        icon: Icons.list,
        title: 'my_requests'.tr,
        subtitle: 'View all requests',
        color: roleTheme.primary,
        onTap: () => Get.toNamed('/demandeur/demandes'),
      ),
    );

    if (user.isCloudTeam) {
      actions.add(
        _ActionButton(
          icon: Icons.cloud_done,
          title: 'validate'.tr,
          subtitle: 'Validate requests',
          color: roleTheme.primary,
          onTap: () => Get.toNamed('/cloud/validation'),
        ),
      );
    }

    if (user.isSupport) {
      actions.addAll([
        _ActionButton(
          icon: Icons.assignment,
          title: 'work_orders'.tr,
          subtitle: 'Manage work orders',
          color: roleTheme.primary,
          onTap: () => Get.toNamed('/support/workorders'),
        ),
        _ActionButton(
          icon: Icons.computer,
          title: 'virtual_machines'.tr,
          subtitle: 'Manage VMs',
          color: roleTheme.primary,
          onTap: () => Get.toNamed('/support/vms'),
        ),
      ]);
    }

    if (user.isAdmin) {
      actions.add(
        _ActionButton(
          icon: Icons.admin_panel_settings,
          title: 'admin_panel'.tr,
          subtitle: 'System settings',
          color: roleTheme.primary,
          onTap: () => Get.toNamed('/admin/dashboard'),
        ),
      );
    }

    return actions;
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -4.0 : 0.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isHovered ? widget.color : Colors.grey.shade300,
                  width: _isHovered ? 2 : 1,
                ),
                color: Theme.of(context).cardColor,
                boxShadow: _isHovered
                    ? [
                  BoxShadow(
                    color: widget.color.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
                    : null,
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.color.withOpacity(0.8),
                          widget.color,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}