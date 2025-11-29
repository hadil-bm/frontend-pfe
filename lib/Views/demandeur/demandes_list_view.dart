import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controller/demandeur_controller.dart';
import '../../Controller/theme_controller.dart';
import '../../config/app_colors.dart';
import '../../config/role_themes.dart';
import '../../utils/AppText.dart';
import '../../utils/date_formatter.dart';

class DemandesListView extends GetView<DemandeurController> {
  const DemandesListView({super.key});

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
          'my_requests',
          style: TextStyle(
            color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: roleTheme.primary),
            onPressed: controller.loadDemandes,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: roleTheme.primary),
          );
        }

        if (controller.demandes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                AppText(
                  'no_requests',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                AppText(
                  'quick_access_to',
                  args: {'action': 'new_request'.tr},
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            int columns = constraints.maxWidth > 1200
                ? 3
                : (constraints.maxWidth > 800 ? 2 : 1);

            return SingleChildScrollView(
              padding: EdgeInsets.all(constraints.maxWidth > 800 ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Summary Cards
                  _buildStatsSummary(roleTheme, themeController),
                  const SizedBox(height: 32),

                  // Requests Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: controller.demandes.length,
                    itemBuilder: (context, index) {
                      final demande = controller.demandes[index];
                      return _DemandeCard(
                        demande: demande,
                        roleTheme: roleTheme,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/demandeur/create'),
        backgroundColor: roleTheme.primary,
        icon: const Icon(Icons.add),
        label: AppText('new_request'),
      ),
    );
  }

  Widget _buildStatsSummary(RoleTheme roleTheme, ThemeController themeController) {
    return Obx(() {
      final total = controller.demandes.length;
      final pending = controller.demandes
          .where((d) => d.status.toUpperCase() == 'EN_ATTENTE')
          .length;
      final approved = controller.demandes
          .where((d) => d.status.toUpperCase() == 'VALIDE')
          .length;

      return Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'total_requests',
              value: '$total',
              color: roleTheme.primary,
              isDark: themeController.isDarkMode.value,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _StatCard(
              label: 'pending',
              value: '$pending',
              color: AppColors.warning,
              isDark: themeController.isDarkMode.value,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _StatCard(
              label: 'approved',
              value: '$approved',
              color: AppColors.success,
              isDark: themeController.isDarkMode.value,
            ),
          ),
        ],
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2a2a2a) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AppText(
                value,
                translate: false,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              ],
          ),
        ],
      ),
    );
  }
}

class _DemandeCard extends StatefulWidget {
  final dynamic demande;
  final RoleTheme roleTheme;

  const _DemandeCard({
    required this.demande,
    required this.roleTheme,
  });

  @override
  State<_DemandeCard> createState() => _DemandeCardState();
}

class _DemandeCardState extends State<_DemandeCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final statusColor = AppColors.getStatusColor(widget.demande.status);
    final themeController = Get.find<ThemeController>();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -4.0 : 0.0),
        child: Card(
          elevation: _isHovered ? 8 : 0,
          shadowColor: widget.roleTheme.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: _isHovered
                  ? widget.roleTheme.primary
                  : (themeController.isDarkMode.value
                  ? const Color(0xFF333333)
                  : Colors.grey.shade200),
              width: _isHovered ? 2 : 1,
            ),
          ),
          child: InkWell(
            onTap: () => Get.toNamed('/demandeur/detail', arguments: widget.demande),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          widget.demande.name,
                          translate: false,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              statusColor.withOpacity(0.8),
                              statusColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: AppText(
                          widget.demande.status.replaceAll('_', ' '),
                          translate: false,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppText(
                    widget.demande.description,
                    translate: false,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SpecBadge(
                        Icons.memory,
                        widget.demande.ram,
                        widget.roleTheme.primary,
                      ),
                      _SpecBadge(
                        Icons.developer_board,
                        widget.demande.cpu,
                        widget.roleTheme.primary,
                      ),
                      _SpecBadge(
                        Icons.storage,
                        widget.demande.disque,
                        widget.roleTheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 6),
                      AppText(
                        'created_on',
                        args: {
                          'date': DateFormatter.formatDate(widget.demande.dateCreation)
                        },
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
          ),
        ),
      ),
    );
  }
}

class _SpecBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SpecBadge(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          AppText(
            label,
            translate: false,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}