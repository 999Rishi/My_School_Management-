import '../models/notification.dart';

class NotificationService {
  // In-memory list to maintain notification data
  List<NotificationModel> _notifications = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _notifications = _getDummyNotifications();
      _initialized = true;
    }
  }

  // Get all notifications
  Stream<List<NotificationModel>> getNotifications() {
    _initializeData();
    return Stream.value(List.from(_notifications));
  }

  // Get notifications for a specific user
  Stream<List<NotificationModel>> getNotificationsForUser(String userId) {
    _initializeData();
    List<NotificationModel> userNotifications = _notifications
        .where(
          (notification) =>
              notification.recipientIds.contains(userId) ||
              notification.recipientType == 'All',
        )
        .toList();
    return Stream.value(List.from(userNotifications));
  }

  // Get notification by ID
  Future<NotificationModel?> getNotificationById(String id) async {
    _initializeData();
    try {
      return _notifications.firstWhere((notification) => notification.id == id);
    } catch (e) {
      return null;
    }
  }

  // Create a new notification
  Future<String?> createNotification(NotificationModel notification) async {
    _initializeData();
    try {
      // Generate a new ID if it's empty
      String id = notification.id;
      if (id.isEmpty) {
        id = 'notification_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new notification with the proper ID
      final newNotification = notification.copyWith(id: id);

      // Add to the list
      _notifications.add(newNotification);

      return id;
    } catch (e) {
      print('Error creating notification: $e');
      return null;
    }
  }

  // Update a notification
  Future<bool> updateNotification(NotificationModel notification) async {
    _initializeData();
    try {
      final index = _notifications.indexWhere((n) => n.id == notification.id);
      if (index != -1) {
        _notifications[index] = notification;
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating notification: $e');
      return false;
    }
  }

  // Delete a notification
  Future<bool> deleteNotification(String id) async {
    _initializeData();
    try {
      _notifications.removeWhere((notification) => notification.id == id);
      return true;
    } catch (e) {
      print('Error deleting notification: $e');
      return false;
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId, String userId) async {
    _initializeData();
    try {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final notification = _notifications[index];

        // Only mark as read if the user is a recipient
        if (notification.recipientIds.contains(userId) ||
            notification.recipientType == 'All') {
          final updatedNotification = notification.copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
          _notifications[index] = updatedNotification;
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error marking notification as read: $e');
      return false;
    }
  }

  // Mark all notifications as read for a user
  Future<bool> markAllAsRead(String userId) async {
    _initializeData();
    try {
      bool hasUpdates = false;
      for (int i = 0; i < _notifications.length; i++) {
        final notification = _notifications[i];

        // Check if user is a recipient and notification is not read
        if ((notification.recipientIds.contains(userId) ||
                notification.recipientType == 'All') &&
            !notification.isRead) {
          final updatedNotification = notification.copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
          _notifications[i] = updatedNotification;
          hasUpdates = true;
        }
      }
      return hasUpdates;
    } catch (e) {
      print('Error marking all notifications as read: $e');
      return false;
    }
  }

  // Helper method to generate dummy notifications for demo mode
  List<NotificationModel> _getDummyNotifications() {
    final now = DateTime.now();

    return [
      NotificationModel(
        id: '1',
        title: 'School Holiday Announcement',
        message:
            'The school will be closed next Monday for a public holiday. All classes are suspended.',
        type: 'Announcement',
        recipientType: 'All',
        senderId: 'admin_1',
        senderName: 'School Administration',
        recipientIds: [],
        isRead: false,
        isUrgent: false,
        attachmentUrls: [],
        createdAt: now.subtract(Duration(days: 1)),
      ),
      NotificationModel(
        id: '2',
        title: 'Parent-Teacher Meeting',
        message:
            'Reminder: Parent-teacher meetings will be held this Friday from 3:00 PM to 6:00 PM.',
        type: 'Reminder',
        recipientType: 'Parents',
        senderId: 'admin_1',
        senderName: 'School Administration',
        recipientIds: ['parent_1', 'parent_2'],
        isRead: false,
        isUrgent: true,
        attachmentUrls: [],
        createdAt: now.subtract(Duration(hours: 12)),
      ),
      NotificationModel(
        id: '3',
        title: 'Math Test Results',
        message:
            'The results for the mid-term math test have been published. Please check the portal.',
        type: 'Announcement',
        recipientType: 'Students',
        senderId: 'teacher_1',
        senderName: 'Mr. Johnson',
        recipientIds: ['student_1', 'student_2', 'student_3'],
        isRead: true,
        isUrgent: false,
        attachmentUrls: [],
        createdAt: now.subtract(Duration(days: 3)),
        readAt: now.subtract(Duration(days: 2)),
      ),
      NotificationModel(
        id: '4',
        title: 'Urgent Security Alert',
        message:
            'Please be informed that the main gate will be closed for maintenance from 2:00 PM to 4:00 PM today.',
        type: 'Alert',
        recipientType: 'All',
        senderId: 'security_1',
        senderName: 'Security Department',
        recipientIds: [],
        isRead: false,
        isUrgent: true,
        attachmentUrls: [],
        createdAt: now.subtract(Duration(hours: 2)),
      ),
    ];
  }
}
