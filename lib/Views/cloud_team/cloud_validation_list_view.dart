import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/cloud_team_controller.dart';
import '../../Controller/theme_controller.dart';
import '../../Model/demande_model.dart';
import '../../config/app_colors.dart';
import '../../config/role_themes.dart';
import '../../utils/AppText.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/status_badge.dart';

class CloudValidationListView extends GetView<CloudTeamController> {
  const CloudValidationListView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final roleTheme = RoleThemes.cloudTeam;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
            'validate_requests',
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
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: themeController.isDarkMode.value
                    ? Colors.grey[800]
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  gradient: roleTheme.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: themeController.isDarkMode.value
                    ? Colors.grey[400]
                    : Colors.grey[600],
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.hourglass_empty, size: 18),
                        const SizedBox(width: 8),
                        AppText('pending'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.rate_review, size: 18),
                        const SizedBox(width: 8),
                        AppText('in_validation'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildDemandesList(controller.demandesEnAttente, roleTheme),
            _buildDemandesList(controller.demandesEnValidation, roleTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildDemandesList(List<DemandeModel> demandes, RoleTheme roleTheme) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: roleTheme.primary),
        );
      }

      if (demandes.isEmpty) {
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
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: demandes.length,
        itemBuilder: (context, index) {
          final demande = demandes[index];
          return _DemandeCard(
            demande: demande,
            roleTheme: roleTheme,
            onTap: () => _showValidationDialog(demande, roleTheme),
          );
        },
      );
    });
  }

  void _showValidationDialog(DemandeModel demande, RoleTheme roleTheme) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 700, maxHeight: 800),
          child: CloudValidationDialog(demande: demande, roleTheme: roleTheme),
        ),
      ),
    );
  }
}

class _DemandeCard extends StatefulWidget {
  final DemandeModel demande;
  final RoleTheme roleTheme;
  final VoidCallback onTap;

  const _DemandeCard({
    required this.demande,
    required this.roleTheme,
    required this.onTap,
  });

  @override
  State<_DemandeCard> createState() => _DemandeCardState();
}

class _DemandeCardState extends State<_DemandeCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -4.0 : 0.0),
        margin: const EdgeInsets.only(bottom: 12),
        child: Card(
          elevation: _isHovered ? 8 : 0,
          shadowColor: widget.roleTheme.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: _isHovered ? widget.roleTheme.primary : Colors.grey.shade200,
              width: _isHovered ? 2 : 1,
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                        ),
                      ),
                      StatusBadge(status: widget.demande.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    widget.demande.description,
                    translate: false,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _InfoChip(icon: Icons.memory, label: widget.demande.ram, color: widget.roleTheme.primary),
                      _InfoChip(icon: Icons.developer_board, label: widget.demande.cpu, color: widget.roleTheme.primary),
                      _InfoChip(icon: Icons.storage, label: widget.demande.disque, color: widget.roleTheme.primary),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    'created_on',
                    args: {'date': DateFormatter.formatDate(widget.demande.dateCreation)},
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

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
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class CloudValidationDialog extends GetView<CloudTeamController> {
  final DemandeModel demande;
  final RoleTheme roleTheme;

  const CloudValidationDialog({
    super.key,
    required this.demande,
    required this.roleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final ipController = TextEditingController();
    final reseauController = TextEditingController();
    final datastoreController = TextEditingController();
    final justificationController = TextEditingController();
    final themeController = Get.find<ThemeController>();
    final isDark = themeController.isDarkMode.value;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2a2a2a) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: roleTheme.gradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.check_circle, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Validate Request',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        demande.name,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Request Info Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: roleTheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: roleTheme.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow('RAM:', demande.ram, roleTheme.primary),
                        const Divider(height: 16),
                        _buildInfoRow('CPU:', demande.cpu, roleTheme.primary),
                        const Divider(height: 16),
                        _buildInfoRow('disk_label'.tr, '${demande.disque} (${demande.typeDisque})', roleTheme.primary),
                        const Divider(height: 16),
                        _buildInfoRow('os_label'.tr, '${demande.os} ${demande.versionOs}', roleTheme.primary),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Network Configuration Section
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: roleTheme.gradient,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AppHeadline(
                        'network_configuration',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildModernTextField(
                    controller: ipController,
                    label: 'ip_address'.tr,
                    hint: '192.168.1.100',
                    icon: Icons.wifi,
                    roleTheme: roleTheme,
                  ),
                  const SizedBox(height: 16),

                  _buildModernTextField(
                    controller: reseauController,
                    label: 'network'.tr,
                    hint: 'VLAN-42',
                    icon: Icons.router,
                    roleTheme: roleTheme,
                  ),
                  const SizedBox(height: 16),

                  _buildModernTextField(
                    controller: datastoreController,
                    label: 'datastore'.tr,
                    hint: 'DS_PROD_01',
                    icon: Icons.storage,
                    roleTheme: roleTheme,
                  ),
                ],
              ),
            ),
          ),

          // Action Buttons
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1a1a1a) : Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Obx(() => controller.isProcessing.value
                ? Center(
              child: CircularProgressIndicator(color: roleTheme.primary),
            )
                : Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (ipController.text.isEmpty ||
                          reseauController.text.isEmpty ||
                          datastoreController.text.isEmpty) {
                        Get.snackbar('error'.tr, 'all_fields_required'.tr);
                        return;
                      }
                      controller.validerDemande(
                        demandeId: demande.id!,
                        adresseIp: ipController.text,
                        reseau: reseauController.text,
                        datastore: datastoreController.text,
                      );
                    },
                    icon: const Icon(Icons.check_circle, size: 22),
                    label: AppText('approve', style: const TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () => _showRefuseDialog(context, justificationController),
                          icon: const Icon(Icons.cancel, size: 20),
                          label: AppText('reject'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () => _showModificationDialog(context, justificationController),
                          icon: const Icon(Icons.edit, size: 20),
                          label: AppText('edit'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.warning,
                            side: const BorderSide(color: AppColors.warning, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required RoleTheme roleTheme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: roleTheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: roleTheme.primary, size: 20),
            filled: true,
            fillColor: roleTheme.primary.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: roleTheme.primary.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: roleTheme.primary.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: roleTheme.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: AppText(
            value,
            translate: false,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _showRefuseDialog(BuildContext context, TextEditingController controller) {
    Get.back();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: AppText('reject_request'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'justification'.tr,
            hintText: 'explain_rejection'.tr,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: AppText('cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) {
                Get.snackbar('error'.tr, 'justification_required'.tr);
                return;
              }
              Get.find<CloudTeamController>().refuserDemande(
                demandeId: demande.id!,
                justification: controller.text,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: AppText('reject'),
          ),
        ],
      ),
    );
  }

  void _showModificationDialog(BuildContext context, TextEditingController controller) {
    Get.back();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: AppText('request_modification'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'justification'.tr,
            hintText: 'explain_modifications'.tr,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: AppText('cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) {
                Get.snackbar('error'.tr, 'justification_required'.tr);
                return;
              }
              Get.find<CloudTeamController>().demanderModification(
                demandeId: demande.id!,
                justification: controller.text,
              );
            },
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: AppText('send'),
          ),
        ],
      ),
    );
  }
}