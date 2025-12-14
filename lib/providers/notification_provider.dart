import 'package:flutter/foundation.dart';
import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all notifications
  Future<void> loadNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notificationService.getNotifications().listen((notificationList) {
        _notifications = notificationList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load notifications.';
      notifyListeners();
    }
  }

  // Load notifications for a specific user
  Future<void> loadNotificationsForUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notificationService.getNotificationsForUser(userId).listen((
        notificationList,
      ) {
        _notifications = notificationList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load notifications for user.';
      notifyListeners();
    }
  }

  // Create a new notification
  Future<bool> createNotification(NotificationModel notification) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _notificationService.createNotification(notification);
      _isLoading = false;
      notifyListeners();

      // Refresh the notification list after creating
      if (id != null) {
        await loadNotifications();
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to create notification.';
      notifyListeners();
      return false;
    }
  }

  // Update a notification
  Future<bool> updateNotification(NotificationModel notification) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _notificationService.updateNotification(
        notification,
      );
      _isLoading = false;
      notifyListeners();

      // Refresh the notification list after updating
      if (success) {
        await loadNotifications();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update notification.';
      notifyListeners();
      return false;
    }
  }

  // Delete a notification
  Future<bool> deleteNotification(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _notificationService.deleteNotification(id);
      if (success) {
        _notifications.removeWhere((notification) => notification.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to delete notification.';
      notifyListeners();
      return false;
    }
  }

  // Get notification by ID
  Future<NotificationModel?> getNotificationById(String id) async {
    return await _notificationService.getNotificationById(id);
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    // In a real app, we would pass the userId as well
    // For now, we'll use a dummy userId
    final userId = 'current_user';
    try {
      bool success = await _notificationService.markAsRead(
        notificationId,
        userId,
      );
      if (success) {
        // Refresh the notification list to show updated read status
        await loadNotifications();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  // Mark all notifications as read
  Future<bool> markAllAsRead() async {
    // In a real app, we would pass the userId as well
    // For now, we'll use a dummy userId
    final userId = 'current_user';
    try {
      bool success = await _notificationService.markAllAsRead(userId);
      if (success) {
        // Refresh the notification list to show updated read status
        await loadNotifications();
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
