import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/firestore_service.dart';

class NotificationProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get isLoading => _isLoading;

  // ─── Initialize ───
  void initializeForUser(String userId) {
    _firestoreService.getUserNotifications(userId).listen((notifications) {
      _notifications = notifications;
      notifyListeners();
    });
  }

  // ─── Mark as Read ───
  Future<void> markAsRead(String notificationId) async {
    await _firestoreService.markNotificationRead(notificationId);
  }

  // ─── Mark All as Read ───
  Future<void> markAllAsRead(String userId) async {
    await _firestoreService.markAllNotificationsRead(userId);
  }

  // ─── Add Notification ───
  Future<void> addNotification({
    required String userId,
    required String title,
    required String body,
    String? resourceId,
  }) async {
    final notification = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      resourceId: resourceId,
      userId: userId,
      createdAt: DateTime.now(),
    );
    await _firestoreService.addNotification(notification);
  }

  void clear() {
    _notifications = [];
    notifyListeners();
  }
}
