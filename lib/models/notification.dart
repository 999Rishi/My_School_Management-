import 'package:flutter/material.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type; // "Announcement", "Alert", "Reminder", etc.
  final String recipientType; // "All", "Students", "Parents", "Teachers"
  final String senderId; // ID of the user who sent the notification
  final String senderName; // Name of the user who sent the notification
  final List<String>
  recipientIds; // IDs of users who should receive this notification
  final bool isRead; // Whether the notification has been read
  final bool isUrgent; // Whether the notification is urgent
  final List<String> attachmentUrls; // URLs of attached files
  final DateTime createdAt; // When the notification was created
  final DateTime? readAt; // When the notification was read
  final DateTime? expiresAt; // When the notification expires

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.recipientType,
    required this.senderId,
    required this.senderName,
    required this.recipientIds,
    required this.isRead,
    required this.isUrgent,
    required this.attachmentUrls,
    required this.createdAt,
    this.readAt,
    this.expiresAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'recipientType': recipientType,
      'senderId': senderId,
      'senderName': senderName,
      'recipientIds': recipientIds,
      'isRead': isRead,
      'isUrgent': isUrgent,
      'attachmentUrls': attachmentUrls,
      'createdAt': createdAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      recipientType: json['recipientType'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      recipientIds: List<String>.from(json['recipientIds']),
      isRead: json['isRead'] as bool,
      isUrgent: json['isUrgent'] as bool,
      attachmentUrls: List<String>.from(json['attachmentUrls']),
      createdAt: DateTime.parse(json['createdAt']),
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
    );
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    String? recipientType,
    String? senderId,
    String? senderName,
    List<String>? recipientIds,
    bool? isRead,
    bool? isUrgent,
    List<String>? attachmentUrls,
    DateTime? createdAt,
    DateTime? readAt,
    DateTime? expiresAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      recipientType: recipientType ?? this.recipientType,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      recipientIds: recipientIds ?? this.recipientIds,
      isRead: isRead ?? this.isRead,
      isUrgent: isUrgent ?? this.isUrgent,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  // Get formatted creation date
  String get formattedCreatedAt {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) {
      // Today - show time only
      return '${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week - show day name
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[createdAt.weekday - 1];
    } else {
      // Older - show date
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  // Get icon based on notification type
  IconData get icon {
    switch (type) {
      case 'Announcement':
        return Icons.announcement;
      case 'Alert':
        return Icons.warning;
      case 'Reminder':
        return Icons.alarm;
      default:
        return Icons.notifications;
    }
  }

  // Get color based on notification type
  Color get color {
    switch (type) {
      case 'Announcement':
        return Colors.blue;
      case 'Alert':
        return Colors.red;
      case 'Reminder':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Check if notification is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
}
