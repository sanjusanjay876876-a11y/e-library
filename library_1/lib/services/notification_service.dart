import 'package:flutter/material.dart';

class NotificationService {
  // Simplified notification service that works without Firebase Messaging
  // FCM requires additional native setup; this handles local notification state

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  Future<void> initialize() async {
    // FCM initialization would go here when fully configured
    debugPrint('NotificationService initialized');
  }

  void updateUnreadCount(int count) {
    unreadCount.value = count;
  }
}
