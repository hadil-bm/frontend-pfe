import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Model/demande_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class CloudTeamService {
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    print("[CloudTeamService] Using token: $token");
    return ApiConstants.authHeaders(token!);
  }

  Future<Map<String, dynamic>> getDemandesEnAttente() async {
    try {
      print("[CloudTeamService] Fetching demandes en attente...");

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.demandesEnAttente}';
      print("[CloudTeamService] GET → $url");

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(ApiConstants.timeout);

      print("[CloudTeamService] Response ${response.statusCode}: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final demandes = data.map((json) => DemandeModel.fromJson(json)).toList();
        return {'success': true, 'demandes': demandes};
      } else {
        return {'success': false, 'message': 'Failed to fetch demandes'};
      }
    } catch (e) {
      print("[CloudTeamService] ERROR getDemandesEnAttente: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getDemandesEnValidation() async {
    try {
      print("[CloudTeamService] Fetching demandes en validation...");

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.demandesEnValidation}';
      print("[CloudTeamService] GET → $url");

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(ApiConstants.timeout);

      print("[CloudTeamService] Response ${response.statusCode}: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final demandes = data.map((json) => DemandeModel.fromJson(json)).toList();
        return {'success': true, 'demandes': demandes};
      } else {
        return {'success': false, 'message': 'Failed to fetch demandes'};
      }
    } catch (e) {
      print("[CloudTeamService] ERROR getDemandesEnValidation: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> validerDemande({
    required String demandeId,
    required String adresseIp,
    required String reseau,
    required String datastore,
  }) async {
    try {
      print("[CloudTeamService] Validating demande $demandeId");
      print("[CloudTeamService] Body: adresseIp=$adresseIp, reseau=$reseau, datastore=$datastore");

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.validerDemande(demandeId)}';
      print("[CloudTeamService] POST → $url");

      final response = await http
          .post(Uri.parse(url),
          headers: headers,
          body: jsonEncode({
            'adresseIp': adresseIp,
            'reseau': reseau,
            'datastore': datastore,
          }))
          .timeout(ApiConstants.timeout);

      print("[CloudTeamService] Response ${response.statusCode}: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'demande': DemandeModel.fromJson(data)};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Validation failed'
        };
      }
    } catch (e) {
      print("[CloudTeamService] ERROR validerDemande: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> refuserDemande({
    required String demandeId,
    required String justification,
  }) async {
    try {
      print("[CloudTeamService] Refusing demande $demandeId");
      print("[CloudTeamService] Justification: $justification");

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.refuserDemande(demandeId)}';
      print("[CloudTeamService] POST → $url");

      final response = await http
          .post(Uri.parse(url),
          headers: headers, body: jsonEncode({'justification': justification}))
          .timeout(ApiConstants.timeout);

      print("[CloudTeamService] Response ${response.statusCode}: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'demande': DemandeModel.fromJson(data)};
      } else {
        return {'success': false, 'message': 'Failed to refuse demande'};
      }
    } catch (e) {
      print("[CloudTeamService] ERROR refuserDemande: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> demanderModification({
    required String demandeId,
    required String justification,
  }) async {
    try {
      print("[CloudTeamService] Demanding modification for $demandeId");
      print("[CloudTeamService] Justification: $justification");

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.demanderModification(demandeId)}';
      print("[CloudTeamService] POST → $url");

      final response = await http
          .post(Uri.parse(url),
          headers: headers, body: jsonEncode({'justification': justification}))
          .timeout(ApiConstants.timeout);

      print("[CloudTeamService] Response ${response.statusCode}: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'demande': DemandeModel.fromJson(data)};
      } else {
        return {'success': false, 'message': 'Failed to request modification'};
      }
    } catch (e) {
      print("[CloudTeamService] ERROR demanderModification: $e");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}