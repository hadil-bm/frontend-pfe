import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controller/demandeur_controller.dart';
import '../../Model/demande_model.dart';
import '../../utils/AppText.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EditDemandeView extends GetView<DemandeurController> {
  EditDemandeView({super.key});

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _typeDisqueController;
  late final TextEditingController _typeVmController;
  late final TextEditingController _osController;
  late final TextEditingController _versionOsController;
  late final TextEditingController _besoinsReseauController;
  late final TextEditingController _besoinsPareFeuController;
  late final TextEditingController _besoinsStockageController;

  // Dropdown values
  final RxString selectedCpu = ''.obs;
  final RxString selectedRam = ''.obs;
  final RxString selectedStorage = ''.obs;

  // Hardware options
  final List<String> cpuOptions = ['1 vCPU', '2 vCPU', '4 vCPU', '8 vCPU', '16 vCPU', '32 vCPU'];
  final List<String> ramOptions = ['2 GB', '4 GB', '8 GB', '16 GB', '32 GB', '64 GB', '128 GB'];
  final List<String> storageOptions = ['50 GB', '100 GB', '250 GB', '500 GB', '1 TB', '2 TB', '5 TB'];

  void _initializeControllers(DemandeModel demande) {
    _nameController = TextEditingController(text: demande.name);
    _descriptionController = TextEditingController(text: demande.description);
    _typeDisqueController = TextEditingController(text: demande.typeDisque);
    _typeVmController = TextEditingController(text: demande.typeVm);
    _osController = TextEditingController(text: demande.os);
    _versionOsController = TextEditingController(text: demande.versionOs);
    _besoinsReseauController = TextEditingController(text: demande.besoinsReseau ?? '');
    _besoinsPareFeuController = TextEditingController(text: demande.besoinsPareFeu ?? '');
    _besoinsStockageController = TextEditingController(text: demande.besoinsStockage ?? '');

    // Set initial dropdown values - IMPORTANT: Must match exactly with options
    selectedCpu.value = demande.cpu;
    selectedRam.value = demande.ram;
    selectedStorage.value = demande.disque;
  }

  @override
  Widget build(BuildContext context) {
    final demande = Get.arguments;

    if (demande == null || demande is! DemandeModel) {
      return Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Demande non trouvée'),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    _initializeControllers(demande);

    return Scaffold(
      appBar: AppBar(
        title: const AppText('edit_request'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;
          final isMedium = constraints.maxWidth > 600;

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isWide ? 32 : 16),
              child: Container(
                constraints: BoxConstraints(maxWidth: isWide ? 1200 : 800),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        color: Colors.blue.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Vous pouvez modifier votre demande avant validation',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // First row - VM Info and Hardware Config
                      if (isMedium)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildVmInfoCard(context),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildHardwareCard(context),
                            ),
                          ],
                        )
                      else ...[
                        _buildVmInfoCard(context),
                        const SizedBox(height: 16),
                        _buildHardwareCard(context),
                      ],

                      const SizedBox(height: 16),

                      // Second row - OS and Specific Needs
                      if (isMedium)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildOsCard(context),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSpecificNeedsCard(context),
                            ),
                          ],
                        )
                      else ...[
                        _buildOsCard(context),
                        const SizedBox(height: 16),
                        _buildSpecificNeedsCard(context),
                      ],

                      const SizedBox(height: 24),
                      Obx(() => CustomButton(
                        text: 'update_request'.tr,
                        isLoading: controller.isUpdating.value,
                        onPressed: () => _handleUpdate(demande),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVmInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeadline('vm_information'),
            const SizedBox(height: 16),
            CustomTextField(
              label: '${'vm_name'.tr} *',
              hint: 'vm_name_hint'.tr,
              controller: _nameController,
              validator: (value) => Validators.required(value, 'vm_name'.tr),
              prefixIcon: const Icon(Icons.computer),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('vm_name_example'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: '${'description'.tr} *',
              hint: 'description_hint'.tr,
              controller: _descriptionController,
              maxLines: 3,
              validator: (value) => Validators.required(value, 'description'.tr),
              prefixIcon: const Icon(Icons.description),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('description_example'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHardwareCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeadline('hardware_config'),
            const SizedBox(height: 16),

            // CPU Dropdown - NO Obx wrapper
            Obx(() {
              final value = selectedCpu.value;
              final isValid = cpuOptions.contains(value) && value.isNotEmpty;

              return DropdownButtonFormField<String>(
                key: ValueKey('cpu_${value}_${cpuOptions.length}'),
                value: isValid ? value : null,
                decoration: InputDecoration(
                  labelText: '${'cpu_vcpu'.tr} *',
                  prefixIcon: const Icon(Icons.memory),
                  border: const OutlineInputBorder(),
                ),
                items: cpuOptions.map((String option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(option),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    selectedCpu.value = newValue;
                  }
                },
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Veuillez sélectionner un CPU'
                    : null,
              );
            }),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('cpu_example'),
            ),
            const SizedBox(height: 16),

            // RAM Dropdown
            Obx(() {
              final value = selectedRam.value;
              final isValid = ramOptions.contains(value) && value.isNotEmpty;

              return DropdownButtonFormField<String>(
                key: ValueKey('ram_${value}_${ramOptions.length}'),
                value: isValid ? value : null,
                decoration: InputDecoration(
                  labelText: '${'ram_gb'.tr} *',
                  prefixIcon: const Icon(Icons.memory),
                  border: const OutlineInputBorder(),
                ),
                items: ramOptions.map((String option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(option),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    selectedRam.value = newValue;
                  }
                },
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Veuillez sélectionner la RAM'
                    : null,
              );
            }),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('ram_example'),
            ),
            const SizedBox(height: 16),

            // Storage Dropdown
            Obx(() {
              final value = selectedStorage.value;
              final isValid = storageOptions.contains(value) && value.isNotEmpty;

              return DropdownButtonFormField<String>(
                key: ValueKey('storage_${value}_${storageOptions.length}'),
                value: isValid ? value : null,
                decoration: InputDecoration(
                  labelText: '${'disk_gb'.tr} *',
                  prefixIcon: const Icon(Icons.storage),
                  border: const OutlineInputBorder(),
                ),
                items: storageOptions.map((String option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(option),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    selectedStorage.value = newValue;
                  }
                },
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Veuillez sélectionner le disque'
                    : null,
              );
            }),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('disk_example'),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: '${'disk_type'.tr} *',
              hint: 'disk_type_hint'.tr,
              controller: _typeDisqueController,
              validator: (value) => Validators.required(value, 'disk_type'.tr),
              prefixIcon: const Icon(Icons.disc_full),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('disk_type_example'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeadline('operating_system'),
            const SizedBox(height: 16),
            CustomTextField(
              label: '${'vm_type'.tr} *',
              hint: 'vm_type_hint'.tr,
              controller: _typeVmController,
              validator: (value) => Validators.required(value, 'vm_type'.tr),
              prefixIcon: const Icon(Icons.computer_outlined),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('vm_type_example'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: '${'os'.tr} *',
              hint: 'os_hint'.tr,
              controller: _osController,
              validator: (value) => Validators.required(value, 'os'.tr),
              prefixIcon: const Icon(Icons.laptop),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('os_example'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: '${'os_version'.tr} *',
              hint: 'os_version_hint'.tr,
              controller: _versionOsController,
              validator: (value) => Validators.required(value, 'os_version'.tr),
              prefixIcon: const Icon(Icons.info_outline),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('os_version_example'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificNeedsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeadline('specific_needs'),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'network_needs'.tr,
              hint: 'network_needs_hint'.tr,
              controller: _besoinsReseauController,
              maxLines: 2,
              prefixIcon: const Icon(Icons.network_check),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('network_needs_example'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'firewall_needs'.tr,
              hint: 'firewall_needs_hint'.tr,
              controller: _besoinsPareFeuController,
              maxLines: 2,
              prefixIcon: const Icon(Icons.security),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('firewall_needs_example'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'storage_needs'.tr,
              hint: 'storage_needs_hint'.tr,
              controller: _besoinsStockageController,
              maxLines: 2,
              prefixIcon: const Icon(Icons.storage_outlined),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('storage_needs_example'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleUpdate(DemandeModel originalDemande) {
    if (_formKey.currentState!.validate()) {
      final updatedDemande = DemandeModel(
        id: originalDemande.id,
        demandeur: originalDemande.demandeur,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        ram: selectedRam.value,
        cpu: selectedCpu.value,
        disque: selectedStorage.value,
        typeDisque: _typeDisqueController.text.trim(),
        typeVm: _typeVmController.text.trim(),
        os: _osController.text.trim(),
        versionOs: _versionOsController.text.trim(),
        besoinsReseau: _besoinsReseauController.text.trim().isEmpty
            ? null
            : _besoinsReseauController.text.trim(),
        besoinsPareFeu: _besoinsPareFeuController.text.trim().isEmpty
            ? null
            : _besoinsPareFeuController.text.trim(),
        besoinsStockage: _besoinsStockageController.text.trim().isEmpty
            ? null
            : _besoinsStockageController.text.trim(),
        status: originalDemande.status,
        dateCreation: originalDemande.dateCreation,
        dateValidation: originalDemande.dateValidation,
        dateProvisionnement: originalDemande.dateProvisionnement,
        dateCompletion: originalDemande.dateCompletion,
      );

      controller.updateDemande(updatedDemande);
    }
  }
}