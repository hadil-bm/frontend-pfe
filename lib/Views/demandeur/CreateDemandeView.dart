import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controller/demandeur_controller.dart';
import '../../Model/demande_model.dart';
import '../../utils/AppText.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CreateDemandeView extends GetView<DemandeurController> {
  CreateDemandeView({super.key});

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _typeDisqueController = TextEditingController();
  final _typeVmController = TextEditingController();
  final _osController = TextEditingController();
  final _versionOsController = TextEditingController();
  final _besoinsReseauController = TextEditingController();
  final _besoinsPareFeuController = TextEditingController();
  final _besoinsStockageController = TextEditingController();

  // Dropdown values
  final RxString selectedCpu = ''.obs;
  final RxString selectedRam = ''.obs;
  final RxString selectedStorage = ''.obs;

  // Hardware options
  final List<String> cpuOptions = ['1 vCPU', '2 vCPU', '4 vCPU', '8 vCPU', '16 vCPU', '32 vCPU'];
  final List<String> ramOptions = ['2 GB', '4 GB', '8 GB', '16 GB', '32 GB', '64 GB', '128 GB'];
  final List<String> storageOptions = ['50 GB', '100 GB', '250 GB', '500 GB', '1 TB', '2 TB', '5 TB'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText('new_vm_request'),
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
                        text: 'create_request'.tr,
                        isLoading: controller.isCreating.value,
                        onPressed: _handleSubmit,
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

            // CPU Dropdown
            Obx(() => DropdownButtonFormField<String>(
              value: selectedCpu.value.isEmpty ? null : selectedCpu.value,
              decoration: InputDecoration(
                labelText: '${'cpu_vcpu'.tr} *',
                prefixIcon: const Icon(Icons.memory),
                border: const OutlineInputBorder(),
              ),
              items: cpuOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  selectedCpu.value = newValue;
                }
              },
              validator: (value) => value == null ? 'Veuillez sélectionner un CPU' : null,
            )),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('cpu_example'),
            ),
            const SizedBox(height: 16),

            // RAM Dropdown
            Obx(() => DropdownButtonFormField<String>(
              value: selectedRam.value.isEmpty ? null : selectedRam.value,
              decoration: InputDecoration(
                labelText: '${'ram_gb'.tr} *',
                prefixIcon: const Icon(Icons.memory),
                border: const OutlineInputBorder(),
              ),
              items: ramOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  selectedRam.value = newValue;
                }
              },
              validator: (value) => value == null ? 'Veuillez sélectionner la RAM' : null,
            )),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: AppCaption('ram_example'),
            ),
            const SizedBox(height: 16),

            // Storage Dropdown
            Obx(() => DropdownButtonFormField<String>(
              value: selectedStorage.value.isEmpty ? null : selectedStorage.value,
              decoration: InputDecoration(
                labelText: '${'disk_gb'.tr} *',
                prefixIcon: const Icon(Icons.storage),
                border: const OutlineInputBorder(),
              ),
              items: storageOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  selectedStorage.value = newValue;
                }
              },
              validator: (value) => value == null ? 'Veuillez sélectionner le disque' : null,
            )),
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

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final demande = DemandeModel(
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
      );

      controller.createDemande(demande);
    }
  }
}