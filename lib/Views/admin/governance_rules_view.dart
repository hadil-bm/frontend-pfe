// lib/Views/admin/governance_rules_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/admin_controller.dart';
import '../../Model/governance_rule_model.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class GovernanceRulesView extends GetView<AdminController> {
  const GovernanceRulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Règles de Gouvernance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadGovernanceRules,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.governanceRules.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.rule_outlined,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucune règle de gouvernance',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.governanceRules.length,
          itemBuilder: (context, index) {
            final rule = controller.governanceRules[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: rule.active
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.textTertiary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    rule.active ? Icons.check_circle : Icons.cancel,
                    color: rule.active ? AppColors.success : AppColors.textTertiary,
                  ),
                ),
                title: Text(
                  rule.nom,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Type: ${rule.type}'),
                    if (rule.maxRam != null || rule.maxCpu != null || rule.maxDisk != null)
                      Text(
                        'Limites: ${rule.maxRam != null ? '${rule.maxRam}GB RAM' : ''} ${rule.maxCpu != null ? '${rule.maxCpu} CPU' : ''} ${rule.maxDisk != null ? '${rule.maxDisk}GB Disk' : ''}',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {
                    // Show options
                  },
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateRuleDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle Règle'),
      ),
    );
  }

  void _showCreateRuleDialog(BuildContext context) {
    final nomController = TextEditingController();
    final typeController = TextEditingController(text: 'RESOURCE_LIMIT');
    final maxRamController = TextEditingController();
    final maxCpuController = TextEditingController();
    final maxDiskController = TextEditingController();

    Get.dialog(
      Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Nouvelle Règle de Gouvernance',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                const Divider(height: 24),
                CustomTextField(
                  label: 'Nom de la règle',
                  hint: 'Ex: Limite RAM Production',
                  controller: nomController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Type',
                  hint: 'RESOURCE_LIMIT',
                  controller: typeController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'RAM Maximum (GB)',
                  hint: '128',
                  controller: maxRamController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'CPU Maximum',
                  hint: '32',
                  controller: maxCpuController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Disque Maximum (GB)',
                  hint: '2000',
                  controller: maxDiskController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                Obx(() => CustomButton(
                  text: 'Créer la règle',
                  isLoading: controller.isProcessing.value,
                  onPressed: () {
                    if (nomController.text.isEmpty) {
                      Get.snackbar('Erreur', 'Le nom est requis');
                      return;
                    }

                    final rule = GovernanceRuleModel(
                      nom: nomController.text,
                      type: typeController.text,
                      maxRam: int.tryParse(maxRamController.text),
                      maxCpu: int.tryParse(maxCpuController.text),
                      maxDisk: int.tryParse(maxDiskController.text),
                    );

                    controller.createGovernanceRule(rule);
                  },
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}