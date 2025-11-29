import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Model/notification_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class NotificationService {
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    print('[NOTIFICATION SERVICE] Loaded token: $token');
    return ApiConstants.authHeaders(token!);
  }

  Future<Map<String, dynamic>> getNotifications() async {
    try {
      print('[NOTIFICATION SERVICE] Fetching notifications...');

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.notifications}';
      print('[API] GET $url');
      print('[API] Headers: $headers');

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(ApiConstants.timeout);

      print('[API] Status Code: ${response.statusCode}');
      print('[API] Response: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final notifications =
        data.map((json) => NotificationModel.fromJson(json)).toList();

        print('[NOTIFICATION SERVICE] Fetched ${notifications.length} notifications');

        return {'success': true, 'notifications': notifications};
      } else {
        return {'success': false, 'message': 'Failed to fetch notifications'};
      }
    } catch (e) {
      print('[ERROR] getNotifications: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> getUnreadCount() async {
    try {
      print('[NOTIFICATION SERVICE] Fetching unread count...');

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.unreadCount}';
      print('[API] GET $url');

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(ApiConstants.timeout);

      print('[API] Status Code: ${response.statusCode}');
      print('[API] Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final count = data['count'] ?? 0;

        print('[NOTIFICATION SERVICE] Unread count: $count');

        return {'success': true, 'count': count};
      } else {
        return {'success': false, 'message': 'Failed to fetch count'};
      }
    } catch (e) {
      print('[ERROR] getUnreadCount: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> markAsRead(String notificationId) async {
    try {
      print('[NOTIFICATION SERVICE] Marking as read: $notificationId');

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.markAsRead(notificationId)}';
      print('[API] PUT $url');

      final response = await http
          .put(Uri.parse(url), headers: headers)
          .timeout(ApiConstants.timeout);

      print('[API] Status Code: ${response.statusCode}');
      print('[API] Response: ${response.body}');

      if (response.statusCode == 200) {
        print('[NOTIFICATION SERVICE] Notification marked as read');
        return {'success': true};
      } else {
        return {'success': false, 'message': 'Failed to mark as read'};
      }
    } catch (e) {
      print('[ERROR] markAsRead: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> markAllAsRead() async {
    try {
      print('[NOTIFICATION SERVICE] Marking all as read...');

      final headers = await _getHeaders();
      final url = '${ApiConstants.baseUrl}${ApiConstants.markAllAsRead}';
      print('[API] PUT $url');

      final response = await http
          .put(Uri.parse(url), headers: headers)
          .timeout(ApiConstants.timeout);

      print('[API] Status Code: ${response.statusCode}');
      print('[API] Response: ${response.body}');

      if (response.statusCode == 200) {
        print('[NOTIFICATION SERVICE] All notifications marked as read');
        return {'success': true};
      } else {
        return {'success': false, 'message': 'Failed to mark all as read'};
      }
    } catch (e) {
      print('[ERROR] markAllAsRead: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }
}