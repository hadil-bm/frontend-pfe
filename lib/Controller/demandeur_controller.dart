import 'package:get/get.dart';

import '../Model/demande_model.dart';
import '../services/demande_service.dart';

class DemandeurController extends GetxController {
  final DemandeService _service = DemandeService();

  final RxList<DemandeModel> demandes = <DemandeModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('[DemandeurController] Controller initialized → loading demandes...');
    loadDemandes();
  }

  Future<void> loadDemandes() async {
    print('[DemandeurController] Fetching demandes...');
    isLoading.value = true;

    final result = await _service.getMesDemandes();

    isLoading.value = false;

    if (result['success']) {
      print('[DemandeurController] Loaded ${result['demandes'].length} demandes.');
      demandes.value = result['demandes'];
    } else {
      print('[DemandeurController] ❌ Error loading demandes: ${result['message']}');
      Get.snackbar('error'.tr, result['message']);
    }
  }

  Future<void> createDemande(DemandeModel demande) async {
    print('[DemandeurController] Creating demande → ${demande.toJson()}');
    isCreating.value = true;

    final result = await _service.createDemande(demande);

    isCreating.value = false;

    if (result['success']) {
      print('[DemandeurController] ✅ Demande created successfully.');
      Get.back();
      Get.snackbar('success'.tr, 'request_created_successfully'.tr);
      loadDemandes();
    } else {
      print('[DemandeurController] ❌ Failed to create demande: ${result['message']}');
      Get.snackbar('error'.tr, result['message']);
    }
  }

  Future<void> updateDemande(DemandeModel demande) async {
    if (demande.id == null) {
      Get.snackbar('error'.tr, 'Demande ID is required for update');
      return;
    }

    print('[DemandeurController] Updating demande → ID: ${demande.id} | DATA: ${demande.toJson()}');
    isUpdating.value = true;

    final result = await _service.updateDemande(demande.id!, demande);

    isUpdating.value = false;

    if (result['success']) {
      print('[DemandeurController] ✅ Demande updated successfully.');
      Get.back();
      Get.snackbar('success'.tr, 'Demande mise à jour avec succès');
      loadDemandes();
    } else {
      print('[DemandeurController] ❌ Failed to update demande: ${result['message']}');
      Get.snackbar('error'.tr, result['message']);
    }
  }

  Future<void> deleteDemande(String id) async {
    print('[DemandeurController] Deleting demande → ID: $id');
    final result = await _service.deleteDemande(id);

    if (result['success']) {
      print('[DemandeurController] ✅ Demande deleted successfully.');
      Get.snackbar('success'.tr, 'request_deleted_successfully'.tr);
      loadDemandes();
    } else {
      print('[DemandeurController] ❌ Failed to delete demande: ${result['message']}');
      Get.snackbar('error'.tr, result['message']);
    }
  }

  List<DemandeModel> get filteredByStatus {
    return demandes;
  }

  // Computed properties for statistics
  int get totalDemandes => demandes.length;

  int get demandesEnAttente =>
      demandes.where((d) => d.status.toUpperCase() == 'EN_ATTENTE').length;

  int get demandesValides =>
      demandes.where((d) => d.status.toUpperCase() == 'VALIDE').length;

  int get demandesEnCours => demandes
      .where((d) =>
  d.status.toUpperCase() == 'EN_VALIDATION' ||
      d.status.toUpperCase() == 'EN_PROVISIONNEMENT')
      .length;
}