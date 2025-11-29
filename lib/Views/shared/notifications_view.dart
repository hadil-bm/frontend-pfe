import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controller/notification_controller.dart';
import '../../Controller/theme_controller.dart';
import '../../config/app_colors.dart';
import '../../config/role_themes.dart';
import '../../utils/AppText.dart';
import '../../utils/date_formatter.dart';

class NotificationsView extends GetView<NotificationController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final roleTheme = RoleThemes.demandeur;

    return Scaffold(
      backgroundColor: themeController.isDarkMode.value
          ? const Color(0xFF1a1a1a)
          : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: roleTheme.primary,
          ),
          onPressed: () => Get.back(),
        ),
        title: AppHeadline(
          'notifications',
          style: TextStyle(
            color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(() => controller.unreadCount.value > 0
              ? Container(
            margin: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: controller.markAllAsRead,
              icon: const Icon(Icons.done_all, size: 18),
              label: AppText(
                'mark_all_read',
                style: const TextStyle(fontSize: 13),
              ),
              style: TextButton.styleFrom(
                foregroundColor: roleTheme.primary,
                backgroundColor: roleTheme.primary.withOpacity(0.1),
              ),
            ),
          )
              : const SizedBox()),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: roleTheme.primary),
          );
        }

        if (controller.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                AppText(
                  'no_notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadNotifications,
          color: roleTheme.primary,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.notifications.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final notification = controller.notifications[index];
              return _NotificationCard(
                notification: notification,
                roleTheme: roleTheme,
                controller: controller,
              );
            },
          ),
        );
      }),
    );
  }
}

class _NotificationCard extends StatefulWidget {
  final dynamic notification;
  final RoleTheme roleTheme;
  final NotificationController controller;

  const _NotificationCard({
    required this.notification,
    required this.roleTheme,
    required this.controller,
  });

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final isDark = themeController.isDarkMode.value;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -2.0 : 0.0),
        child: Card(
          elevation: _isHovered ? 4 : 0,
          color: widget.notification.isRead
              ? (isDark ? const Color(0xFF2a2a2a) : Colors.white)
              : widget.roleTheme.primary.withOpacity(0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: widget.notification.isRead
                  ? (isDark ? const Color(0xFF333333) : Colors.grey.shade200)
                  : widget.roleTheme.primary.withOpacity(0.3),
              width: widget.notification.isRead ? 1 : 2,
            ),
          ),
          child: InkWell(
            onTap: () {
              if (!widget.notification.isRead) {
                widget.controller.markAsRead(widget.notification.id!);
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: widget.notification.isRead
                          ? LinearGradient(
                        colors: [
                          AppColors.textTertiary.withOpacity(0.6),
                          AppColors.textTertiary,
                        ],
                      )
                          : widget.roleTheme.gradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: widget.notification.isRead
                          ? null
                          : [
                        BoxShadow(
                          color: widget.roleTheme.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.notification.isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppText(
                                widget.notification.titre,
                                translate: false,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: widget.notification.isRead
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                ),
                              ),
                            ),
                            if (!widget.notification.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: widget.roleTheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          widget.notification.message,
                          translate: false,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            AppText(
                              DateFormatter.formatRelative(
                                widget.notification.dateCreation,
                              ),
                              translate: false,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!widget.notification.isRead)
                    IconButton(
                      icon: Icon(
                        Icons.mark_email_read,
                        color: widget.roleTheme.primary,
                      ),
                      onPressed: () => widget.controller
                          .markAsRead(widget.notification.id!),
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