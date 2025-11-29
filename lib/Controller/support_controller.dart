import 'package:get/get.dart';

import '../Model/vm_model.dart';
import '../Model/workorder_model.dart';
import '../services/support_service.dart';

class SupportController extends GetxController {
  final SupportService _service = SupportService();

  final RxList<WorkOrderModel> workordersEnAttente = <WorkOrderModel>[].obs;
  final RxList<WorkOrderModel> mesWorkorders = <WorkOrderModel>[].obs;
  final RxList<VmModel> vms = <VmModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    Get.log("🔄 SupportController initialized — Loading workorders & VMs");
    loadWorkorders();
    loadVms();
  }

  Future<void> loadWorkorders() async {
    Get.log("📥 Loading workorders...");
    isLoading.value = true;

    final result1 = await _service.getWorkordersEnAttente();
    if (result1['success']) {
      Get.log("✅ Loaded ${result1['workorders'].length} workorders en attente");
      workordersEnAttente.value = result1['workorders'];
    } else {
      Get.log("❌ Failed to load workorders en attente: ${result1['message']}");
    }

    final result2 = await _service.getMesWorkorders();
    if (result2['success']) {
      Get.log("✅ Loaded ${result2['workorders'].length} mes workorders");
      mesWorkorders.value = result2['workorders'];
    } else {
      Get.log("❌ Failed to load mes workorders: ${result2['message']}");
    }

    isLoading.value = false;
  }

  Future<void> loadVms() async {
    Get.log("📥 Loading VMs...");
    final result = await _service.getAllVms();

    if (result['success']) {
      Get.log("✅ Loaded ${result['vms'].length} VMs");
      vms.value = result['vms'];
    } else {
      Get.log("❌ Failed to load VMs: ${result['message']}");
    }
  }

  Future<void> assignerWorkorder(String workorderId) async {
    Get.log("📝 Assigning workorder: $workorderId");
    isProcessing.value = true;

    final result = await _service.assignerWorkorder(workorderId);

    isProcessing.value = false;

    if (result['success']) {
      Get.log("✅ Workorder assigned successfully");
      Get.snackbar('Succès', 'Work order assigné');
      loadWorkorders();
    } else {
      Get.log("❌ Failed to assign workorder: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> demarrerWorkorder(String workorderId) async {
    Get.log("▶️ Starting workorder: $workorderId");
    isProcessing.value = true;

    final result = await _service.demarrerWorkorder(workorderId);

    isProcessing.value = false;

    if (result['success']) {
      Get.log("✅ Workorder started");
      Get.snackbar('Succès', 'Work order démarré');
      loadWorkorders();
    } else {
      Get.log("❌ Failed to start workorder: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> completerEtape({
    required String workorderId,
    required String etape,
  }) async {
    Get.log("📌 Completing step '$etape' for workorder: $workorderId");
    isProcessing.value = true;

    final result = await _service.completerEtape(
      workorderId: workorderId,
      etape: etape,
    );

    isProcessing.value = false;

    if (result['success']) {
      Get.log("✅ Step completed");
      Get.snackbar('Succès', 'Étape complétée');
      loadWorkorders();
    } else {
      Get.log("❌ Failed to complete step: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> creerVm({
    required String workorderId,
    required String vmName,
  }) async {
    Get.log("🖥️ Creating VM '$vmName' for workorder: $workorderId");
    isProcessing.value = true;

    final result = await _service.creerVm(
      workorderId: workorderId,
      vmName: vmName,
    );

    isProcessing.value = false;

    if (result['success']) {
      Get.log("✅ VM created successfully");
      Get.snackbar('Succès', 'VM créée avec succès');
      loadWorkorders();
      loadVms();
    } else {
      Get.log("❌ Failed to create VM: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> finaliserWorkorder(String workorderId) async {
    Get.log("🔚 Finalizing workorder: $workorderId");
    isProcessing.value = true;

    final result = await _service.finaliserWorkorder(workorderId);

    isProcessing.value = false;

    if (result['success']) {
      Get.log("✅ Workorder finalized");
      Get.snackbar('Succès', 'Work order finalisé');
      loadWorkorders();
    } else {
      Get.log("❌ Failed to finalize workorder: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }
}