import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Model/demande_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class DemandeService {
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    print('[DemandeService] Loaded token for request.');
    return ApiConstants.authHeaders(token!);
  }

  Future<Map<String, dynamic>> createDemande(DemandeModel demande) async {
    print('[DemandeService] Sending createDemande request → ${demande.toJson()}');
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.createDemande}'),
        headers: headers,
        body: jsonEncode(demande.toJson()),
      ).timeout(ApiConstants.timeout);

      print('[DemandeService] Response: ${response.statusCode} | ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {'success': true, 'demande': DemandeModel.fromJson(data)};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Failed to create demande'
        };
      }
    } catch (e) {
      print('[DemandeService] ❌ Exception: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getMesDemandes() async {
    print('[DemandeService] Fetching mes demandes...');
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.mesDemandes}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[DemandeService] Response: ${response.statusCode} | ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final demandes = data.map((json) => DemandeModel.fromJson(json)).toList();
        return {'success': true, 'demandes': demandes};
      } else {
        return {'success': false, 'message': 'Failed to fetch demandes'};
      }
    } catch (e) {
      print('[DemandeService] ❌ Exception: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getDemande(String id) async {
    print('[DemandeService] Fetching demande ID: $id');
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getDemande(id)}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[DemandeService] Response: ${response.statusCode} | ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'demande': DemandeModel.fromJson(data)};
      } else {
        return {'success': false, 'message': 'Failed to fetch demande'};
      }
    } catch (e) {
      print('[DemandeService] ❌ Exception: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateDemande(String id, DemandeModel demande) async {
    print('[DemandeService] Updating demande → ID: $id | DATA: ${demande.toUpdateJson()}');
    try {
      final headers = await _getHeaders();

      final updatePayload = demande.toUpdateJson();
      print('[DemandeService] Request payload: ${jsonEncode(updatePayload)}');

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.updateDemande(id)}'),
        headers: headers,
        body: jsonEncode(updatePayload),
      ).timeout(ApiConstants.timeout);

      print('[DemandeService] Response: ${response.statusCode} | ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'demande': DemandeModel.fromJson(data)};
      } else {
        final errorBody = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        final errorMessage = errorBody['message'] ?? errorBody['error'] ?? 'Failed to update demande';
        print('[DemandeService] Error: $errorMessage');
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      print('[DemandeService] ❌ Exception: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteDemande(String id) async {
    print('[DemandeService] Deleting demande → ID: $id');
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.deleteDemande(id)}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      print('[DemandeService] Response: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true};
      } else {
        return {'success': false, 'message': 'Failed to delete demande'};
      }
    } catch (e) {
      print('[DemandeService] ❌ Exception: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}