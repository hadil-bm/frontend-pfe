import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../Model/user_model.dart';
import '../services/auth_service.dart';
import '../config/api_constants.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    try {
      isLoading.value = true;
      isLoggedIn.value = await _authService.isLoggedIn();

      if (isLoggedIn.value) {
        currentUser.value = await _authService.getCurrentUser();
      }
    } catch (e) {
      Get.log("Error in checkLoginStatus: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String username, String password) async {
    isLoading.value = true;
    final result = await _authService.login(username, password);
    isLoading.value = false;

    if (result['success']) {
      currentUser.value = result['user'];
      isLoggedIn.value = true;
      Get.offAllNamed('/dashboard');
      Get.snackbar('Success', 'welcome'.tr + ', ${currentUser.value?.username}!');
    } else {
      Get.snackbar('Error', result['message']);
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    required List<String> roles,
  }) async {
    isLoading.value = true;
    final result = await _authService.register(
      username: username,
      email: email,
      password: password,
      roles: roles,
    );
    isLoading.value = false;

    if (result['success']) {
      Get.back();
      Get.snackbar('Success', 'Registration successful! Please login.');
    } else {
      Get.snackbar('Error', result['message']);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      isLoading.value = false;

      if (response.statusCode == 200) {
        Get.back();
        Get.snackbar(
          'Success',
          'Reset link sent to your email',
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar('Error', 'Failed to send reset link');
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Network error: $e');
    }
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'token': token,
          'newPassword': newPassword,
        }),
      );

      isLoading.value = false;

      if (response.statusCode == 200) {
        Get.offAllNamed('/login');
        Get.snackbar(
          'Success',
          'Password reset successful! Please login.',
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar('Error', 'Invalid or expired token');
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Network error: $e');
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }

  bool hasRole(String role) {
    return currentUser.value?.hasRole(role) ?? false;
  }
}