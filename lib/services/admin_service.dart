import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../Model/governance_rule_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class AdminService {
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    Get.log("🔐 Using token: $token");
    return ApiConstants.authHeaders(token!);
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    Get.log("📡 GET dashboard stats API call...");
    try {
      final headers = await _getHeaders();
      Get.log("📡 Headers: $headers");

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.dashboardStats}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      Get.log("📡 Dashboard stats response code: ${response.statusCode}");
      Get.log("📡 Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'stats': data};
      } else {
        return {'success': false, 'message': 'Failed to fetch stats'};
      }
    } catch (e) {
      Get.log("❌ Error fetching dashboard stats: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getGovernanceRules() async {
    Get.log("📡 GET governance rules API call...");
    try {
      final headers = await _getHeaders();
      Get.log("📡 Headers: $headers");

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.governanceRules}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      Get.log("📡 Rules response code: ${response.statusCode}");
      Get.log("📡 Response body: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final rules = data.map((json) => GovernanceRuleModel.fromJson(json)).toList();
        return {'success': true, 'rules': rules};
      } else {
        return {'success': false, 'message': 'Failed to fetch rules'};
      }
    } catch (e) {
      Get.log("❌ Error fetching rules: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> createGovernanceRule(GovernanceRuleModel rule) async {
    Get.log("📡 POST create rule with body: ${rule.toJson()}");

    try {
      final headers = await _getHeaders();
      Get.log("📡 Headers: $headers");

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.governanceRules}'),
        headers: headers,
        body: jsonEncode(rule.toJson()),
      ).timeout(ApiConstants.timeout);

      Get.log("📡 Create rule status: ${response.statusCode}");
      Get.log("📡 Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {'success': true, 'rule': GovernanceRuleModel.fromJson(data)};
      } else {
        return {'success': false, 'message': 'Failed to create rule'};
      }
    } catch (e) {
      Get.log("❌ Error creating rule: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateUserRoles({
    required String userId,
    required List<String> roles,
  }) async {
    Get.log("📡 PUT update roles for user $userId → $roles");

    try {
      final headers = await _getHeaders();
      Get.log("📡 Headers: $headers");

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.updateUserRoles(userId)}'),
        headers: headers,
        body: jsonEncode({'roles': roles}),
      ).timeout(ApiConstants.timeout);

      Get.log("📡 Update roles status: ${response.statusCode}");
      Get.log("📡 Response: ${response.body}");

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {'success': false, 'message': 'Failed to update roles'};
      }
    } catch (e) {
      Get.log("❌ Error updating roles: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}
