import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/support_controller.dart';
import '../../Controller/theme_controller.dart';
import '../../Model/workorder_model.dart';
import '../../config/app_colors.dart';
import '../../config/role_themes.dart';
import '../../utils/AppText.dart';

class WorkordersListView extends GetView<SupportController> {
  const WorkordersListView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final roleTheme = RoleThemes.support;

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
            'work_orders',
            style: TextStyle(
              color: themeController.isDarkMode.value ? Colors.white : Colors.black87,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: roleTheme.primary),
              onPressed: controller.loadWorkorders,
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
                        const Icon(Icons.assignment_ind, size: 18),
                        const SizedBox(width: 8),
                        AppText('my_orders'),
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
            _buildWorkordersList(
              controller.workordersEnAttente,
              roleTheme,
              showAssignButton: true,
            ),
            _buildWorkordersList(
              controller.mesWorkorders,
              roleTheme,
              showAssignButton: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkordersList(
      List<WorkOrderModel> workorders,
      RoleTheme roleTheme, {
        required bool showAssignButton,
      }) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: roleTheme.primary),
        );
      }

      if (workorders.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_outlined, size: 64, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              AppText(
                'no_work_orders',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: workorders.length,
        itemBuilder: (context, index) {
          final wo = workorders[index];
          return _WorkOrderCard(
            workOrder: wo,
            roleTheme: roleTheme,
            showAssignButton: showAssignButton,
            controller: controller,
          );
        },
      );
    });
  }
}

class _WorkOrderCard extends StatelessWidget {
  final WorkOrderModel workOrder;
  final RoleTheme roleTheme;
  final bool showAssignButton;
  final SupportController controller;

  const _WorkOrderCard({
    required this.workOrder,
    required this.roleTheme,
    required this.showAssignButton,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    'WO-${workOrder.id?.substring(0, 8) ?? ''}',
                    translate: false,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.getStatusColor(workOrder.status).withOpacity(0.8),
                        AppColors.getStatusColor(workOrder.status),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText(
                    workOrder.status,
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
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: workOrder.progressPercentage / 100,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  workOrder.status == 'COMPLETE' ? AppColors.success : roleTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  'steps_completed',
                  args: {
                    'completed': '${workOrder.etapesCompletees.length}',
                    'total': '${workOrder.etapes.length}',
                  },
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                AppText(
                  '${workOrder.progressPercentage}%',
                  translate: false,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: roleTheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (showAssignButton)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => controller.assignerWorkorder(workOrder.id!),
                  icon: const Icon(Icons.person_add, size: 18),
                  label: AppText('assign_to_me'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: roleTheme.primary,
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showWorkorderDetail(workOrder),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: roleTheme.primary,
                        side: BorderSide(color: roleTheme.primary),
                      ),
                      child: AppText('details'),
                    ),
                  ),
                  if (workOrder.status == 'EN_ATTENTE') ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => controller.demarrerWorkorder(workOrder.id!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: roleTheme.primary,
                        ),
                        child: AppText('start'),
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _showWorkorderDetail(WorkOrderModel workorder) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: WorkorderDetailDialog(workorder: workorder, roleTheme: roleTheme),
        ),
      ),
    );
  }
}

class WorkorderDetailDialog extends StatefulWidget {
  final WorkOrderModel workorder;
  final RoleTheme roleTheme;

  const WorkorderDetailDialog({
    super.key,
    required this.workorder,
    required this.roleTheme,
  });

  @override
  State<WorkorderDetailDialog> createState() => _WorkorderDetailDialogState();
}

class _WorkorderDetailDialogState extends State<WorkorderDetailDialog> {
  late List<String> completedSteps;
  final vmNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    completedSteps = List.from(widget.workorder.etapesCompletees);
  }

  @override
  void dispose() {
    vmNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SupportController>();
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
              gradient: widget.roleTheme.gradient,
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
                  child: const Icon(Icons.assignment, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Work Order Details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'WO-${widget.workorder.id?.substring(0, 8) ?? ''}',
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
                  // Progress Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.roleTheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: widget.roleTheme.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Progress',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${completedSteps.length}/${widget.workorder.etapes.length}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: widget.roleTheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: completedSteps.length / widget.workorder.etapes.length,
                            minHeight: 8,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              completedSteps.length == widget.workorder.etapes.length
                                  ? AppColors.success
                                  : widget.roleTheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Steps Section
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: widget.roleTheme.gradient,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AppHeadline(
                        'steps_to_complete',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ...widget.workorder.etapes.map((etape) {
                    final isCompleted = completedSteps.contains(etape);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? widget.roleTheme.primary.withOpacity(0.05)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCompleted
                              ? widget.roleTheme.primary.withOpacity(0.3)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: CheckboxListTile(
                        title: AppText(
                          etape,
                          translate: false,
                          style: TextStyle(
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                            color: isCompleted ? AppColors.textSecondary : null,
                          ),
                        ),
                        value: isCompleted,
                        activeColor: widget.roleTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onChanged: isCompleted
                            ? null
                            : (value) {
                          if (value == true) {
                            setState(() {
                              completedSteps.add(etape);
                            });
                            controller.completerEtape(
                              workorderId: widget.workorder.id!,
                              etape: etape,
                            );
                          }
                        },
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 24),

                  // Create VM Section
                  if (widget.workorder.status == 'EN_COURS') ...[
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 24,
                          decoration: BoxDecoration(
                            gradient: widget.roleTheme.gradient,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        AppHeadline(
                          'create_vm',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildModernTextField(
                      controller: vmNameController,
                      label: 'vm_name'.tr,
                      hint: 'Ex: vm-prod-01',
                      icon: Icons.computer,
                      roleTheme: widget.roleTheme,
                    ),
                  ],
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
              child: CircularProgressIndicator(color: widget.roleTheme.primary),
            )
                : Column(
              children: [
                if (widget.workorder.status == 'EN_COURS') ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (vmNameController.text.isEmpty) {
                          Get.snackbar('error'.tr, 'vm_name_required'.tr);
                          return;
                        }
                        controller.creerVm(
                          workorderId: widget.workorder.id!,
                          vmName: vmNameController.text,
                        );
                      },
                      icon: const Icon(Icons.add_circle, size: 22),
                      label: AppText('create_vm', style: const TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.roleTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (widget.workorder.status == 'EN_COURS' &&
                    completedSteps.length == widget.workorder.etapes.length)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          controller.finaliserWorkorder(widget.workorder.id!),
                      icon: const Icon(Icons.check_circle, size: 22),
                      label: AppText('finalize_workorder',
                          style: const TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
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
}