import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

import '../Model/user_model.dart';
import '../config/api_constants.dart';
import '../utils/storage_service.dart';

class AuthService {
  final StorageService _storage = StorageService();

  Future<Map<String, dynamic>> login(String username, String password) async {
    Get.log("📡 Sending login request for user: $username");

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}'),
        headers: ApiConstants.defaultHeaders,
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(ApiConstants.timeout);

      Get.log("📥 Login response status: ${response.statusCode}");
      Get.log("📥 Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];

        if (token != null) {
          Get.log("🔑 Token received and saved.");

          // Save token
          await _storage.saveToken(token);

          // ✅ CRITICAL FIX: Parse and save user data from response
          final userJson = data['user'] ?? data;
          final user = UserModel.fromJson(userJson);

          // Save user data to storage
          await _storage.saveUserData(
            userId: user.id ?? '',
            username: user.username,
            email: user.email,
            roles: user.roles,
          );

          Get.log("👤 User data saved: ${user.username} | roles: ${user.roles}");

          return {
            'success': true,
            'user': user,
            'message': data['message'] ?? 'Login successful',
          };
        } else {
          Get.log("❌ No token received from backend!");
          return {'success': false, 'message': 'No token received'};
        }

      } else if (response.statusCode == 401) {
        Get.log("❌ Invalid credentials");
        return {'success': false, 'message': 'Invalid username or password'};
      } else {
        final err = jsonDecode(response.body);
        Get.log("❌ Login error: ${err['message']}");
        return {'success': false, 'message': err['message'] ?? 'Login failed'};
      }

    } catch (e, stack) {
      Get.log("❌ Login exception: $e\n$stack");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required List<String> roles,
  }) async {

    Get.log("📡 Sending registration request for: $username | roles: $roles");

    try {
      final cleanRoles = roles.map((r) => r.startsWith('ROLE_') ? r.substring(5) : r).toList();
      Get.log("Adjusted roles sent to backend: $cleanRoles");

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}'),
        headers: ApiConstants.defaultHeaders,
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'role': cleanRoles,
        }),
      ).timeout(ApiConstants.timeout);

      Get.log("📥 Registration response: ${response.statusCode}");
      Get.log("📥 Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Registration successful'};
      } else {
        return {'success': false, 'message': response.body};
      }

    } catch (e, stack) {
      Get.log("❌ Registration exception: $e\n$stack");
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<void> logout() async {
    Get.log("🗑 Clearing storage (logout)");
    await _storage.clearAll();
  }

  Future<bool> isLoggedIn() async {
    final status = await _storage.isLoggedIn();
    Get.log("🔍 isLoggedIn from storage: $status");
    return status;
  }

  Future<UserModel?> getCurrentUser() async {
    Get.log("📦 Loading user from storage...");

    final userId = await _storage.getUserId();
    final username = await _storage.getUsername();
    final email = await _storage.getEmail();
    final roles = await _storage.getRoles();

    Get.log("Loaded: id=$userId | username=$username | email=$email | roles=$roles");

    if (username == null || email == null) {
      Get.log("⚠️ No valid user in storage.");
      return null;
    }

    return UserModel(
      id: userId,
      username: username,
      email: email,
      roles: roles ?? [],
    );
  }
}