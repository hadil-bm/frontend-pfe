import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Model/monitoring_metrics_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class MonitoringService {
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    return ApiConstants.authHeaders(token!);
  }

  Future<Map<String, dynamic>> getVmMetrics(String vmId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.vmMetrics(vmId)}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final metrics = data.map((json) => MonitoringMetricsModel.fromJson(json)).toList();
        return {'success': true, 'metrics': metrics};
      } else {
        return {'success': false, 'message': 'Failed to fetch metrics'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getAlerts() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.alerts}'),
        headers: headers,
      ).timeout(ApiConstants.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final metrics = data.map((json) => MonitoringMetricsModel.fromJson(json)).toList();
        return {'success': true, 'alerts': metrics};
      } else {
        return {'success': false, 'message': 'Failed to fetch alerts'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}