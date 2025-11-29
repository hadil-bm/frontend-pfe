// lib/Views/admin/admin_dashboard_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/admin_controller.dart';
import '../../config/app_colors.dart';

class AdminDashboardView extends GetView<AdminController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadDashboardStats,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isWide ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vue d\'ensemble',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),

                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      _StatCard(
                        title: 'Total Demandes',
                        value: '${controller.totalDemandes}',
                        icon: Icons.inbox,
                        color: AppColors.primary,
                      ),
                      _StatCard(
                        title: 'En Attente',
                        value: '${controller.demandesEnAttente}',
                        icon: Icons.hourglass_empty,
                        color: AppColors.warning,
                      ),
                      _StatCard(
                        title: 'Validées',
                        value: '${controller.demandesValides}',
                        icon: Icons.check_circle,
                        color: AppColors.success,
                      ),
                      _StatCard(
                        title: 'Total VMs',
                        value: '${controller.totalVms}',
                        icon: Icons.computer,
                        color: AppColors.info,
                      ),
                      _StatCard(
                        title: 'VMs Actives',
                        value: '${controller.vmsRunning}',
                        icon: Icons.play_circle,
                        color: AppColors.success,
                      ),
                      _StatCard(
                        title: 'CPU Moyen',
                        value: '${controller.avgCpuUsage.toStringAsFixed(1)}%',
                        icon: Icons.memory,
                        color: AppColors.secondary,
                      ),
                      _StatCard(
                        title: 'RAM Moyenne',
                        value: '${controller.avgRamUsage.toStringAsFixed(1)}%',
                        icon: Icons.storage,
                        color: AppColors.accent,
                      ),
                      _StatCard(
                        title: 'Alertes',
                        value: '${controller.alertCount}',
                        icon: Icons.warning,
                        color: AppColors.error,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Quick Actions
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Get.toNamed('/admin/governance'),
                          icon: const Icon(Icons.rule),
                          label: const Text('Règles de Gouvernance'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Get.toNamed('/admin/users'),
                          icon: const Icon(Icons.people),
                          label: const Text('Gestion Utilisateurs'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}