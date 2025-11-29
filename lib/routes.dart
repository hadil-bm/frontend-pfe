import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'Controller/auth_controller.dart';
import 'Controller/cloud_team_controller.dart';
import 'Controller/demandeur_controller.dart';
import 'Controller/notification_controller.dart';
import 'Controller/support_controller.dart';
import 'Controller/theme_controller.dart';
import 'SplashView.dart';
import 'Views/auth/forgot_password_view.dart';
import 'Views/auth/login_view.dart';
import 'Views/auth/register_view.dart';
import 'Views/auth/reset_password_view.dart';
import 'Views/cloud_team/cloud_validation_list_view.dart';
import 'Views/dashboard_view.dart';
import 'Views/demandeur/CreateDemandeView.dart';
import 'Views/demandeur/EditDemandeView.dart';
import 'Views/demandeur/DemandeDetailView.dart';
import 'Views/demandeur/demandes_list_view.dart';
import 'Views/shared/notifications_view.dart';
import 'Views/shared/profile_view.dart';
import 'Views/support/vms_list_view.dart';
import 'Views/support/workorders_list_view.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password/:token';
  static const String dashboard = '/dashboard';
  static const String profile = '/profile';

  // Demandeur routes
  static const String demandesList = '/demandeur/demandes';
  static const String createDemande = '/demandeur/create';
  static const String editDemande = '/demandeur/edit';
  static const String demandeDetail = '/demandeur/detail';

  // Cloud Team routes
  static const String cloudValidation = '/cloud/validation';

  // Support routes
  static const String workorders = '/support/workorders';
  static const String vms = '/support/vms';

  // Shared routes
  static const String notifications = '/notifications';

  static final routes = [
    GetPage(
      name: splash,
      page: () => const SplashView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ThemeController());
      }),
    ),
    GetPage(
      name: login,
      page: () => LoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
        Get.lazyPut(() => ThemeController());
      }),
    ),
    GetPage(
      name: register,
      page: () => RegisterView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
      }),
    ),
    GetPage(
      name: forgotPassword,
      page: () => ForgotPasswordView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
      }),
    ),
    GetPage(
      name: resetPassword,
      page: () => ResetPasswordView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
      }),
    ),
    GetPage(
      name: dashboard,
      page: () => const DashboardView(),
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
        Get.lazyPut(() => ThemeController());
      }),
    ),
    GetPage(
      name: profile,
      page: () => const ProfileView(),
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
        Get.lazyPut(() => ThemeController());
      }),
    ),
    GetPage(
      name: demandesList,
      page: () => const DemandesListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DemandeurController());
      }),
    ),
    GetPage(
      name: createDemande,
      page: () => CreateDemandeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DemandeurController());
      }),
    ),
    GetPage(
      name: editDemande,
      page: () => EditDemandeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DemandeurController());
      }),
    ),
    GetPage(
      name: demandeDetail,
      page: () => const DemandeDetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DemandeurController());
      }),
    ),
    GetPage(
      name: cloudValidation,
      page: () => const CloudValidationListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CloudTeamController());
      }),
    ),
    GetPage(
      name: workorders,
      page: () => const WorkordersListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SupportController());
      }),
    ),
    GetPage(
      name: vms,
      page: () => const VmsListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SupportController());
      }),
    ),
    GetPage(
      name: notifications,
      page: () => const NotificationsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => NotificationController());
      }),
    ),
  ];
}

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    try {
      final authController = Get.find<AuthController>();
      if (!authController.isLoggedIn.value) {
        return const RouteSettings(name: AppRoutes.login);
      }
    } catch (e) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}