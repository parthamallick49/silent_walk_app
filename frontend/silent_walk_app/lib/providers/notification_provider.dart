import 'package:flutter/foundation.dart';
import '../models/notification.dart';

class NotificationProvider with ChangeNotifier {
  final List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => _notifications;

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification); // newest on top
    notifyListeners();
  }

  void markAsRead(String id) {
    int index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] =
          AppNotification(
            id: _notifications[index].id,
            title: _notifications[index].title,
            body: _notifications[index].body,
            timestamp: _notifications[index].timestamp,
            isRead: true,
          );
      notifyListeners();
    }
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }
}
