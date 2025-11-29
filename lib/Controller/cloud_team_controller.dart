import 'package:get/get.dart';

import '../Model/demande_model.dart';
import '../services/cloud_team_service.dart';

class CloudTeamController extends GetxController {
  final CloudTeamService _service = CloudTeamService();

  final RxList<DemandeModel> demandesEnAttente = <DemandeModel>[].obs;
  final RxList<DemandeModel> demandesEnValidation = <DemandeModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;

  @override
  void onInit() {
    print("[CloudTeamController] onInit() called — loading demandes...");
    super.onInit();
    loadDemandes();
  }

  Future<void> loadDemandes() async {
    print("[CloudTeamController] Loading demandes...");

    isLoading.value = true;

    final result1 = await _service.getDemandesEnAttente();
    print("[CloudTeamController] Result demandesEnAttente: $result1");

    if (result1['success']) {
      demandesEnAttente.value = result1['demandes'];
      print("[CloudTeamController] demandesEnAttente loaded: ${demandesEnAttente.length}");
    }

    final result2 = await _service.getDemandesEnValidation();
    print("[CloudTeamController] Result demandesEnValidation: $result2");

    if (result2['success']) {
      demandesEnValidation.value = result2['demandes'];
      print("[CloudTeamController] demandesEnValidation loaded: ${demandesEnValidation.length}");
    }

    isLoading.value = false;
    print("[CloudTeamController] Loading demandes finished.");
  }

  Future<void> validerDemande({
    required String demandeId,
    required String adresseIp,
    required String reseau,
    required String datastore,
  }) async {
    print("[CloudTeamController] Validating demande: $demandeId");

    isProcessing.value = true;

    final result = await _service.validerDemande(
      demandeId: demandeId,
      adresseIp: adresseIp,
      reseau: reseau,
      datastore: datastore,
    );

    print("[CloudTeamController] Validation result: $result");

    isProcessing.value = false;

    if (result['success']) {
      print("[CloudTeamController] Demande validated successfully.");
      Get.back();
      Get.snackbar('Succès', 'Demande validée avec succès');
      loadDemandes();
    } else {
      print("[CloudTeamController] Validation failed: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> refuserDemande({
    required String demandeId,
    required String justification,
  }) async {
    print("[CloudTeamController] Refusing demande: $demandeId");
    print("[CloudTeamController] Justification: $justification");

    isProcessing.value = true;

    final result = await _service.refuserDemande(
      demandeId: demandeId,
      justification: justification,
    );

    print("[CloudTeamController] Refuse result: $result");

    isProcessing.value = false;

    if (result['success']) {
      Get.back();
      print("[CloudTeamController] Demande refused successfully.");
      Get.snackbar('Succès', 'Demande refusée');
      loadDemandes();
    } else {
      print("[CloudTeamController] Error refusing demande: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> demanderModification({
    required String demandeId,
    required String justification,
  }) async {
    print("[CloudTeamController] Demanding modification for demande: $demandeId");
    print("[CloudTeamController] Justification: $justification");

    isProcessing.value = true;

    final result = await _service.demanderModification(
      demandeId: demandeId,
      justification: justification,
    );

    print("[CloudTeamController] Modification request result: $result");

    isProcessing.value = false;

    if (result['success']) {
      Get.back();
      print("[CloudTeamController] Modification request sent.");
      Get.snackbar('Succès', 'Modification demandée');
      loadDemandes();
    } else {
      print("[CloudTeamController] Error requesting modification: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }
}