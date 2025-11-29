import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Model/vm_model.dart';
import '../Model/workorder_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class SupportService {
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    print('[SupportService] Retrieved token: $token');
    return ApiConstants.authHeaders(token!);
  }

  Future<Map<String, dynamic>> getWorkordersEnAttente() async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] GET workordersEnAttente with headers: $headers');

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.workordersEnAttente}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final workorders = data.map((json) => WorkOrderModel.fromJson(json)).toList();
        print('[SupportService] Parsed ${workorders.length} workorders');
        return {'success': true, 'workorders': workorders};
      } else {
        print('[SupportService] Failed to fetch workorders');
        return {'success': false, 'message': 'Failed to fetch workorders'};
      }
    } catch (e) {
      print('[SupportService] Exception in getWorkordersEnAttente: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getMesWorkorders() async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] GET mesWorkorders with headers: $headers');

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mesWorkorders}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final workorders = data.map((json) => WorkOrderModel.fromJson(json)).toList();
        print('[SupportService] Parsed ${workorders.length} workorders');
        return {'success': true, 'workorders': workorders};
      } else {
        print('[SupportService] Failed to fetch mesWorkorders');
        return {'success': false, 'message': 'Failed to fetch workorders'};
      }
    } catch (e) {
      print('[SupportService] Exception in getMesWorkorders: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> assignerWorkorder(String workorderId) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] POST assignerWorkorder $workorderId with headers: $headers');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.assignerWorkorder(workorderId)}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[SupportService] Workorder assigned successfully: ${data['id']}');
        return {'success': true, 'workorder': WorkOrderModel.fromJson(data)};
      } else {
        print('[SupportService] Failed to assign workorder $workorderId');
        return {'success': false, 'message': 'Failed to assign workorder'};
      }
    } catch (e) {
      print('[SupportService] Exception in assignerWorkorder: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> demarrerWorkorder(String workorderId) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] POST demarrerWorkorder $workorderId with headers: $headers');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.demarrerWorkorder(workorderId)}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[SupportService] Workorder started successfully: ${data['id']}');
        return {'success': true, 'workorder': WorkOrderModel.fromJson(data)};
      } else {
        print('[SupportService] Failed to start workorder $workorderId');
        return {'success': false, 'message': 'Failed to start workorder'};
      }
    } catch (e) {
      print('[SupportService] Exception in demarrerWorkorder: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> completerEtape({
    required String workorderId,
    required String etape,
  }) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] POST completerEtape $workorderId, etape: $etape');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.completerEtape(workorderId)}'),
        headers: headers,
        body: jsonEncode({'etape': etape}),
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[SupportService] Step completed successfully for workorder $workorderId');
        return {'success': true, 'workorder': WorkOrderModel.fromJson(data)};
      } else {
        print('[SupportService] Failed to complete step for workorder $workorderId');
        return {'success': false, 'message': 'Failed to complete step'};
      }
    } catch (e) {
      print('[SupportService] Exception in completerEtape: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> creerVm({
    required String workorderId,
    required String vmName,
  }) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] POST creerVm $vmName for workorder $workorderId');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.creerVm(workorderId)}'),
        headers: headers,
        body: jsonEncode({'vmName': vmName}),
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('[SupportService] VM created successfully: ${data['id']}');
        return {'success': true, 'vm': VmModel.fromJson(data)};
      } else {
        print('[SupportService] Failed to create VM $vmName');
        return {'success': false, 'message': 'Failed to create VM'};
      }
    } catch (e) {
      print('[SupportService] Exception in creerVm: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> finaliserWorkorder(String workorderId) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] POST finaliserWorkorder $workorderId');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.finaliserWorkorder(workorderId)}'),
        headers: headers,
        body: jsonEncode({'resultat': 'Provisionnement terminé avec succès'}),
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[SupportService] Workorder finalized successfully: ${data['id']}');
        return {'success': true, 'workorder': WorkOrderModel.fromJson(data)};
      } else {
        print('[SupportService] Failed to finalize workorder $workorderId');
        return {'success': false, 'message': 'Failed to finalize workorder'};
      }
    } catch (e) {
      print('[SupportService] Exception in finaliserWorkorder: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getAllVms() async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] GET all VMs with headers: $headers');

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.vms}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final vms = data.map((json) => VmModel.fromJson(json)).toList();
        print('[SupportService] Parsed ${vms.length} VMs');
        return {'success': true, 'vms': vms};
      } else {
        print('[SupportService] Failed to fetch VMs');
        return {'success': false, 'message': 'Failed to fetch VMs'};
      }
    } catch (e) {
      print('[SupportService] Exception in getAllVms: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getVmsByDemande(String demandeId) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] GET VMs for demande $demandeId');

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getVmsByDemande(demandeId)}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final vms = data.map((json) => VmModel.fromJson(json)).toList();
        print('[SupportService] Parsed ${vms.length} VMs for demande $demandeId');
        return {'success': true, 'vms': vms};
      } else {
        print('[SupportService] Failed to fetch VMs for demande $demandeId');
        return {'success': false, 'message': 'Failed to fetch VMs'};
      }
    } catch (e) {
      print('[SupportService] Exception in getVmsByDemande: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateVmStatus({
    required String vmId,
    required String status,
  }) async {
    try {
      final headers = await _getHeaders();
      print('[SupportService] PUT updateVmStatus $vmId to status: $status');

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.updateVmStatus(vmId)}'),
        headers: headers,
        body: jsonEncode({'status': status}),
      ).timeout(ApiConstants.timeout);

      print('[SupportService] Response status: ${response.statusCode}');
      print('[SupportService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[SupportService] VM status updated successfully: ${data['id']}');
        return {'success': true, 'vm': VmModel.fromJson(data)};
      } else {
        print('[SupportService] Failed to update VM status for $vmId');
        return {'success': false, 'message': 'Failed to update VM status'};
      }
    } catch (e) {
      print('[SupportService] Exception in updateVmStatus: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}