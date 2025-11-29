import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/support_controller.dart';
import '../../Controller/theme_controller.dart';
import '../../config/app_colors.dart';
import '../../config/role_themes.dart';
import '../../utils/AppText.dart';

class VmsListView extends GetView<SupportController> {
  const VmsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final roleTheme = RoleThemes.support;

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
          'virtual_machines',
          style: TextStyle(
            color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: roleTheme.primary),
            onPressed: controller.loadVms,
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

        if (controller.vms.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.computer_outlined,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                AppText(
                  'no_vms',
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

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildVMsTable(
                controller.vms,
                roleTheme,
                themeController.isDarkMode.value,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildVMsTable(List vms, RoleTheme roleTheme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2a2a2a) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: roleTheme.gradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _HeaderCell('vm_name', true)),
                Expanded(flex: 1, child: _HeaderCell('status', true)),
                Expanded(flex: 1, child: _HeaderCell('cpu_vcpu', true)),
                Expanded(flex: 1, child: _HeaderCell('ram_gb', true)),
                Expanded(flex: 1, child: _HeaderCell('disk_gb', true)),
                Expanded(flex: 1, child: _HeaderCell('monitored', true)),
              ],
            ),
          ),
          // Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vms.length,
            separatorBuilder: (_, __) => Divider(
              color: isDark ? const Color(0xFF333333) : Colors.grey.shade200,
              height: 1,
            ),
            itemBuilder: (context, index) {
              final vm = vms[index];
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: roleTheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.computer,
                              color: roleTheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppText(
                              vm.name,
                              translate: false,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.getStatusColor(vm.status).withOpacity(0.8),
                              AppColors.getStatusColor(vm.status),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: AppText(
                            vm.status,
                            translate: false,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: _DataCell(vm.cpu),
                    ),
                    Expanded(
                      flex: 1,
                      child: _DataCell(vm.ram),
                    ),
                    Expanded(
                      flex: 1,
                      child: _DataCell(vm.disque),
                    ),
                    Expanded(
                      flex: 1,
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: vm.monitored
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            vm.monitored ? Icons.check_circle : Icons.cancel,
                            size: 18,
                            color: vm.monitored ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final bool isWhite;

  const _HeaderCell(this.text, [this.isWhite = false]);

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: isWhite ? Colors.white : AppColors.textPrimary,
        fontSize: 13,
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;

  const _DataCell(this.text);

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      translate: false,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}