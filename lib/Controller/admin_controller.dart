import 'package:get/get.dart';

import '../Model/governance_rule_model.dart';
import '../services/admin_service.dart';

class AdminController extends GetxController {
  final AdminService _service = AdminService();

  final RxMap<String, dynamic> stats = <String, dynamic>{}.obs;
  final RxList<GovernanceRuleModel> governanceRules = <GovernanceRuleModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    Get.log("🔧 AdminController initialized");
    loadDashboardStats();
    loadGovernanceRules();
  }

  Future<void> loadDashboardStats() async {
    Get.log("📊 Loading dashboard stats...");
    isLoading.value = true;

    final result = await _service.getDashboardStats();

    isLoading.value = false;
    Get.log("📊 Dashboard stats response: $result");

    if (result['success']) {
      stats.value = result['stats'];
      Get.log("✅ Dashboard stats loaded successfully");
    } else {
      Get.log("❌ Error loading stats: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> loadGovernanceRules() async {
    Get.log("📜 Loading governance rules...");

    final result = await _service.getGovernanceRules();

    Get.log("📜 Governance rules response: $result");

    if (result['success']) {
      governanceRules.value = result['rules'];
      Get.log("✅ Governance rules loaded successfully");
    } else {
      Get.log("❌ Error loading rules: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> createGovernanceRule(GovernanceRuleModel rule) async {
    Get.log("➕ Creating governance rule: ${rule.toJson()}");

    isProcessing.value = true;
    final result = await _service.createGovernanceRule(rule);
    isProcessing.value = false;

    Get.log("➕ Create rule response: $result");

    if (result['success']) {
      Get.log("✅ Rule created successfully");
      Get.back();
      Get.snackbar('Succès', 'Règle créée avec succès');
      loadGovernanceRules();
    } else {
      Get.log("❌ Error creating rule: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  Future<void> updateUserRoles({
    required String userId,
    required List<String> roles,
  }) async {
    Get.log("🔄 Updating user roles for userId=$userId with roles=$roles");

    isProcessing.value = true;
    final result = await _service.updateUserRoles(
      userId: userId,
      roles: roles,
    );
    isProcessing.value = false;

    Get.log("🔄 Update roles response: $result");

    if (result['success']) {
      Get.log("✅ Roles updated successfully");
      Get.snackbar('Succès', 'Rôles mis à jour');
    } else {
      Get.log("❌ Error updating roles: ${result['message']}");
      Get.snackbar('Erreur', result['message']);
    }
  }

  // Stats helpers
  int get totalDemandes => stats['totalDemandes'] ?? 0;
  int get demandesEnAttente => stats['demandesEnAttente'] ?? 0;
  int get demandesValides => stats['demandesValides'] ?? 0;
  int get totalVms => stats['totalVms'] ?? 0;
  int get vmsRunning => stats['vmsRunning'] ?? 0;
  double get avgCpuUsage => (stats['avgCpuUsage'] ?? 0.0).toDouble();
  double get avgRamUsage => (stats['avgRamUsage'] ?? 0.0).toDouble();
  int get alertCount => stats['alertCount'] ?? 0;
}