import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notification.dart';
import '../providers/notification_provider.dart';

class NotificationManagementScreen extends StatefulWidget {
  const NotificationManagementScreen({super.key});

  @override
  State<NotificationManagementScreen> createState() =>
      _NotificationManagementScreenState();
}

class _NotificationManagementScreenState
    extends State<NotificationManagementScreen> {
  String _selectedType = 'all';
  String _selectedRecipientType = 'all';
  bool _showUnreadOnly = false;

  @override
  void initState() {
    super.initState();
    // Load notifications when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationProvider = Provider.of<NotificationProvider>(
        context,
        listen: false,
      );
      notificationProvider.loadNotifications();
    });
  }

  void _sendNotification() {
    // TODO: Implement send notification functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Send notification functionality to be implemented'),
      ),
    );
  }

  void _viewNotificationDetails(NotificationModel notification) {
    // TODO: Implement view notification details functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'View notification details functionality to be implemented',
        ),
      ),
    );
  }

  void _deleteNotification(NotificationModel notification) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Notification'),
          content: Text(
            'Are you sure you want to delete "${notification.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final notificationProvider = Provider.of<NotificationProvider>(
                  context,
                  listen: false,
                );
                bool success = await notificationProvider.deleteNotification(
                  notification.id,
                );
                if (success) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notification deleted successfully'),
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete notification'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _markAsRead(NotificationModel notification) async {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    bool success = await notificationProvider.markAsRead(notification.id);
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification marked as read')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to mark notification as read')),
        );
      }
    }
  }

  void _refreshNotifications() {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    notificationProvider.loadNotifications();
  }

  List<NotificationModel> _filterNotifications(
    List<NotificationModel> notificationList,
  ) {
    List<NotificationModel> filtered = notificationList;

    // Filter by type if not 'all'
    if (_selectedType != 'all') {
      filtered = filtered
          .where((notification) => notification.type == _selectedType)
          .toList();
    }

    // Filter by recipient type if not 'all'
    if (_selectedRecipientType != 'all') {
      filtered = filtered
          .where(
            (notification) =>
                notification.recipientType == _selectedRecipientType,
          )
          .toList();
    }

    // Filter by read status if showUnreadOnly is true
    if (_showUnreadOnly) {
      filtered = filtered
          .where((notification) => !notification.isRead)
          .toList();
    }

    // Sort by creation date (newest first)
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Announcements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshNotifications,
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          List<NotificationModel> filteredNotifications = _filterNotifications(
            notificationProvider.notifications,
          );

          return Column(
            children: [
              // Filters
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Type',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text('All Types'),
                              ),
                              DropdownMenuItem(
                                value: 'Announcement',
                                child: Text('Announcement'),
                              ),
                              DropdownMenuItem(
                                value: 'Alert',
                                child: Text('Alert'),
                              ),
                              DropdownMenuItem(
                                value: 'Reminder',
                                child: Text('Reminder'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value ?? 'all';
                              });
                            },
                            initialValue: _selectedType,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Recipient',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text('All Recipients'),
                              ),
                              DropdownMenuItem(
                                value: 'All',
                                child: Text('All Users'),
                              ),
                              DropdownMenuItem(
                                value: 'Students',
                                child: Text('Students'),
                              ),
                              DropdownMenuItem(
                                value: 'Parents',
                                child: Text('Parents'),
                              ),
                              DropdownMenuItem(
                                value: 'Teachers',
                                child: Text('Teachers'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedRecipientType = value ?? 'all';
                              });
                            },
                            initialValue: _selectedRecipientType,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            title: const Text('Show unread only'),
                            trailing: Switch(
                              value: _showUnreadOnly,
                              onChanged: (value) {
                                setState(() {
                                  _showUnreadOnly = value;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Notifications list
              if (notificationProvider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _refreshNotifications();
                    },
                    child: ListView.builder(
                      itemCount: filteredNotifications.length,
                      itemBuilder: (context, index) {
                        final notification = filteredNotifications[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(
                                            notification.icon,
                                            color: notification.color,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              notification.title,
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: notification.isRead
                                                    ? Colors.grey
                                                    : Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!notification.isRead)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                          vertical: 4.0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            4.0,
                                          ),
                                        ),
                                        child: const Text(
                                          'New',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  notification.message,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: notification.isRead
                                        ? Colors.grey
                                        : Colors.black87,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      notification.senderName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      notification.formattedCreatedAt,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    if (notification.isUrgent) ...[
                                      const SizedBox(width: 16),
                                      Icon(
                                        Icons.priority_high,
                                        size: 16,
                                        color: Colors.red,
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'Urgent',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${notification.recipientType} • ${notification.type}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        if (!notification.isRead)
                                          TextButton(
                                            onPressed: () =>
                                                _markAsRead(notification),
                                            child: const Text('Mark Read'),
                                          ),
                                        TextButton(
                                          onPressed: () =>
                                              _viewNotificationDetails(
                                                notification,
                                              ),
                                          child: const Text('View Details'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              _deleteNotification(notification),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _sendNotification,
        child: const Icon(Icons.add),
      ),
    );
  }
}
