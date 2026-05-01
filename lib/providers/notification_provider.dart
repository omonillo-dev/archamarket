import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotification {
  final String title;
  final String message;
  final DateTime timestamp;
  bool isRead;

  AppNotification({
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });
}

class NotificationProvider extends ChangeNotifier {
  bool _isEnabled = true;
  List<AppNotification> _notifications = [];

  bool get isEnabled => _isEnabled;
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  NotificationProvider() {
    _loadSettings();
    // Simulate initial notification
    _notifications.add(AppNotification(
      title: "Xush kelibsiz!",
      message: "ARCHA MARKET ilovasiga xush kelibsiz. Qarzdorlaringizni nazorat qiling.",
      timestamp: DateTime.now(),
    ));
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool('notifications_enabled') ?? true;
    notifyListeners();
  }

  void toggleNotifications(bool value) async {
    _isEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    notifyListeners();
  }

  void addNotification(String title, String message) {
    if (!_isEnabled) return;
    _notifications.insert(0, AppNotification(
      title: title,
      message: message,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }
}
