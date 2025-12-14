class Message {
  final String id;
  final String senderId; // ID of the user who sent the message
  final String senderName; // Name of the user who sent the message
  final String recipientId; // ID of the user who received the message
  final String recipientName; // Name of the user who received the message
  final String content; // Content of the message
  final MessageType type; // Type of message (text, image, file, etc.)
  final List<String> attachmentUrls; // URLs of attached files
  final DateTime timestamp; // When the message was sent
  final bool isRead; // Whether the message has been read
  final String?
  conversationId; // ID of the conversation this message belongs to

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.recipientId,
    required this.recipientName,
    required this.content,
    required this.type,
    required this.attachmentUrls,
    required this.timestamp,
    required this.isRead,
    this.conversationId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'content': content,
      'type': type.toString().split('.').last, // Store enum as string
      'attachmentUrls': attachmentUrls,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'conversationId': conversationId,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      recipientId: json['recipientId'] as String,
      recipientName: json['recipientName'] as String,
      content: json['content'] as String,
      type: _parseMessageType(json['type'] as String),
      attachmentUrls: List<String>.from(json['attachmentUrls']),
      timestamp: DateTime.parse(json['timestamp']),
      isRead: json['isRead'] as bool,
      conversationId: json['conversationId'] as String?,
    );
  }

  // Copy with method for updating
  Message copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? recipientId,
    String? recipientName,
    String? content,
    MessageType? type,
    List<String>? attachmentUrls,
    DateTime? timestamp,
    bool? isRead,
    String? conversationId,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      content: content ?? this.content,
      type: type ?? this.type,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      conversationId: conversationId ?? this.conversationId,
    );
  }

  // Get formatted timestamp
  String get formattedTimestamp {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today - show time only
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week - show day name
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[timestamp.weekday - 1];
    } else {
      // Older - show date
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  // Check if message was sent today
  bool get isSentToday {
    final now = DateTime.now();
    return now.year == timestamp.year &&
        now.month == timestamp.month &&
        now.day == timestamp.day;
  }

  // Check if message has attachments
  bool get hasAttachments {
    return attachmentUrls.isNotEmpty;
  }
}

// Message type enum
enum MessageType { text, image, file, audio, video }

// Helper method to parse message type from string
MessageType _parseMessageType(String type) {
  switch (type) {
    case 'text':
      return MessageType.text;
    case 'image':
      return MessageType.image;
    case 'file':
      return MessageType.file;
    case 'audio':
      return MessageType.audio;
    case 'video':
      return MessageType.video;
    default:
      return MessageType.text;
  }
}

// Conversation model
class Conversation {
  final String id;
  final String participant1Id; // ID of first participant
  final String participant1Name; // Name of first participant
  final String participant2Id; // ID of second participant
  final String participant2Name; // Name of second participant
  final List<Message> messages; // List of messages in the conversation
  final DateTime createdAt; // When the conversation was created
  final DateTime updatedAt; // When the conversation was last updated
  final String lastMessage; // Content of the last message
  final String lastMessageSenderId; // ID of the sender of the last message
  final DateTime lastMessageTimestamp; // Timestamp of the last message

  Conversation({
    required this.id,
    required this.participant1Id,
    required this.participant1Name,
    required this.participant2Id,
    required this.participant2Name,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
    required this.lastMessage,
    required this.lastMessageSenderId,
    required this.lastMessageTimestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participant1Id': participant1Id,
      'participant1Name': participant1Name,
      'participant2Id': participant2Id,
      'participant2Name': participant2Name,
      'messages': messages.map((message) => message.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastMessage': lastMessage,
      'lastMessageSenderId': lastMessageSenderId,
      'lastMessageTimestamp': lastMessageTimestamp.toIso8601String(),
    };
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      participant1Id: json['participant1Id'] as String,
      participant1Name: json['participant1Name'] as String,
      participant2Id: json['participant2Id'] as String,
      participant2Name: json['participant2Name'] as String,
      messages: (json['messages'] as List)
          .map(
            (message) => Message.fromJson(Map<String, dynamic>.from(message)),
          )
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      lastMessage: json['lastMessage'] as String,
      lastMessageSenderId: json['lastMessageSenderId'] as String,
      lastMessageTimestamp: DateTime.parse(json['lastMessageTimestamp']),
    );
  }

  // Copy with method for updating
  Conversation copyWith({
    String? id,
    String? participant1Id,
    String? participant1Name,
    String? participant2Id,
    String? participant2Name,
    List<Message>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? lastMessage,
    String? lastMessageSenderId,
    DateTime? lastMessageTimestamp,
  }) {
    return Conversation(
      id: id ?? this.id,
      participant1Id: participant1Id ?? this.participant1Id,
      participant1Name: participant1Name ?? this.participant1Name,
      participant2Id: participant2Id ?? this.participant2Id,
      participant2Name: participant2Name ?? this.participant2Name,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      lastMessageTimestamp: lastMessageTimestamp ?? this.lastMessageTimestamp,
    );
  }

  // Get the other participant's name (not the current user)
  String getOtherParticipantName(String currentUserId) {
    return currentUserId == participant1Id
        ? participant2Name
        : participant1Name;
  }

  // Get the other participant's ID (not the current user)
  String getOtherParticipantId(String currentUserId) {
    return currentUserId == participant1Id ? participant2Id : participant1Id;
  }

  // Check if conversation has unread messages for a user
  bool hasUnreadMessages(String currentUserId) {
    return messages.any(
      (message) => message.recipientId == currentUserId && !message.isRead,
    );
  }

  // Get unread message count for a user
  int getUnreadMessageCount(String currentUserId) {
    return messages
        .where(
          (message) => message.recipientId == currentUserId && !message.isRead,
        )
        .length;
  }
}
