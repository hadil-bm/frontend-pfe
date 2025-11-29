import 'package:get/get.dart';
import '../Model/notification_model.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController {
  final NotificationService _service = NotificationService();

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('[NOTIFICATION CONTROLLER] Initialized');
    loadNotifications();
    loadUnreadCount();
  }

  Future<void> loadNotifications() async {
    print('[NOTIFICATION CONTROLLER] Loading notifications...');
    isLoading.value = true;

    final result = await _service.getNotifications();
    isLoading.value = false;

    if (result['success']) {
      notifications.value = result['notifications'];
      print('[NOTIFICATION CONTROLLER] Loaded ${notifications.length} notifications');
    } else {
      print('[ERROR] loadNotifications: ${result['message']}');
    }
  }

  Future<void> loadUnreadCount() async {
    print('[NOTIFICATION CONTROLLER] Loading unread count...');

    final result = await _service.getUnreadCount();

    if (result['success']) {
      unreadCount.value = result['count'];
      print('[NOTIFICATION CONTROLLER] Unread count updated: ${unreadCount.value}');
    } else {
      print('[ERROR] loadUnreadCount: ${result['message']}');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    print('[NOTIFICATION CONTROLLER] Mark as read: $notificationId');

    final result = await _service.markAsRead(notificationId);

    if (result['success']) {
      loadNotifications();
      loadUnreadCount();
    } else {
      print('[ERROR] markAsRead: ${result['message']}');
    }
  }

  Future<void> markAllAsRead() async {
    print('[NOTIFICATION CONTROLLER] Marking ALL as read...');

    final result = await _service.markAllAsRead();

    if (result['success']) {
      Get.snackbar('Succès', 'Toutes les notifications sont marquées comme lues');
      loadNotifications();
      loadUnreadCount();
    } else {
      print('[ERROR] markAllAsRead: ${result['message']}');
    }
  }

  List<NotificationModel> get unreadNotifications {
    final list = notifications.where((n) => !n.isRead).toList();
    print('[NOTIFICATION CONTROLLER] Unread filtered: ${list.length}');
    return list;
  }

  List<NotificationModel> get readNotifications {
    final list = notifications.where((n) => n.isRead).toList();
    print('[NOTIFICATION CONTROLLER] Read filtered: ${list.length}');
    return list;
  }
}