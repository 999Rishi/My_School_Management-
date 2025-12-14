import '../models/message.dart';

class MessageService {
  // In-memory lists to maintain message data
  List<Conversation> _conversations = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _conversations = _getDummyConversations();
      _initialized = true;
    }
  }

  // Get all conversations for a user
  Stream<List<Conversation>> getConversationsForUser(String userId) {
    _initializeData();
    List<Conversation> userConversations = _conversations
        .where(
          (conversation) =>
              conversation.participant1Id == userId ||
              conversation.participant2Id == userId,
        )
        .toList();
    return Stream.value(List.from(userConversations));
  }

  // Get messages for a conversation
  Stream<List<Message>> getMessagesForConversation(String conversationId) {
    _initializeData();
    try {
      final conversation = _conversations.firstWhere(
        (conversation) => conversation.id == conversationId,
      );
      return Stream.value(List.from(conversation.messages));
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Send a new message
  Future<String?> sendMessage(Message message) async {
    _initializeData();
    try {
      // Generate a new ID if it's empty
      String id = message.id;
      if (id.isEmpty) {
        id = 'message_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new message with the proper ID
      final newMessage = message.copyWith(id: id);

      // Add to the conversation
      if (message.conversationId != null) {
        final conversationIndex = _conversations.indexWhere(
          (conversation) => conversation.id == message.conversationId,
        );
        if (conversationIndex != -1) {
          final conversation = _conversations[conversationIndex];

          // Add message to conversation
          List<Message> updatedMessages = List<Message>.from(
            conversation.messages,
          );
          updatedMessages.add(newMessage);

          // Update last message info
          final updatedConversation = conversation.copyWith(
            messages: updatedMessages,
            lastMessage: newMessage.content,
            lastMessageSenderId: newMessage.senderId,
            lastMessageTimestamp: newMessage.timestamp,
            updatedAt: DateTime.now(),
          );

          _conversations[conversationIndex] = updatedConversation;
        }
      }

      return id;
    } catch (e) {
      print('Error sending message: $e');
      return null;
    }
  }

  // Start a new conversation
  Future<String?> startConversation(Conversation conversation) async {
    _initializeData();
    try {
      // Generate a new ID if it's empty
      String id = conversation.id;
      if (id.isEmpty) {
        id = 'conversation_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new conversation with the proper ID
      final newConversation = conversation.copyWith(id: id);

      // Add to the list
      _conversations.add(newConversation);

      return id;
    } catch (e) {
      print('Error starting conversation: $e');
      return null;
    }
  }

  // Mark messages as read
  Future<bool> markMessagesAsRead(String conversationId, String userId) async {
    _initializeData();
    try {
      final conversationIndex = _conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (conversationIndex != -1) {
        final conversation = _conversations[conversationIndex];

        // Update messages to mark as read
        List<Message> updatedMessages = conversation.messages.map((message) {
          if (message.recipientId == userId && !message.isRead) {
            return message.copyWith(isRead: true);
          }
          return message;
        }).toList();

        // Update the conversation
        final updatedConversation = conversation.copyWith(
          messages: updatedMessages,
          updatedAt: DateTime.now(),
        );

        _conversations[conversationIndex] = updatedConversation;
        return true;
      }
      return false;
    } catch (e) {
      print('Error marking messages as read: $e');
      return false;
    }
  }

  // Helper method to generate dummy conversations for demo mode
  List<Conversation> _getDummyConversations() {
    final now = DateTime.now();

    return [
      Conversation(
        id: 'conv_1',
        participant1Id: 'user123',
        participant1Name: 'Current User',
        participant2Id: 'teacher_1',
        participant2Name: 'Mr. Johnson',
        messages: [
          Message(
            id: 'msg_1',
            senderId: 'teacher_1',
            senderName: 'Mr. Johnson',
            recipientId: 'user123',
            recipientName: 'Current User',
            content: 'Hello, how are you doing with your math homework?',
            type: MessageType.text,
            attachmentUrls: [],
            timestamp: now.subtract(Duration(hours: 2)),
            isRead: true,
            conversationId: 'conv_1',
          ),
          Message(
            id: 'msg_2',
            senderId: 'user123',
            senderName: 'Current User',
            recipientId: 'teacher_1',
            recipientName: 'Mr. Johnson',
            content:
                'Hi Mr. Johnson, I\'m doing well. I finished the homework and have a question about problem 5.',
            type: MessageType.text,
            attachmentUrls: [],
            timestamp: now.subtract(Duration(hours: 1)),
            isRead: true,
            conversationId: 'conv_1',
          ),
          Message(
            id: 'msg_3',
            senderId: 'teacher_1',
            senderName: 'Mr. Johnson',
            recipientId: 'user123',
            recipientName: 'Current User',
            content: 'Great! What\'s your question about problem 5?',
            type: MessageType.text,
            attachmentUrls: [],
            timestamp: now.subtract(Duration(minutes: 30)),
            isRead: false,
            conversationId: 'conv_1',
          ),
        ],
        createdAt: now.subtract(Duration(days: 1)),
        updatedAt: now.subtract(Duration(minutes: 30)),
        lastMessage: 'Great! What\'s your question about problem 5?',
        lastMessageSenderId: 'teacher_1',
        lastMessageTimestamp: now.subtract(Duration(minutes: 30)),
      ),
      Conversation(
        id: 'conv_2',
        participant1Id: 'user123',
        participant1Name: 'Current User',
        participant2Id: 'parent_1',
        participant2Name: 'John Doe (Parent)',
        messages: [
          Message(
            id: 'msg_4',
            senderId: 'parent_1',
            senderName: 'John Doe (Parent)',
            recipientId: 'user123',
            recipientName: 'Current User',
            content:
                'Don\'t forget about the parent-teacher meeting tomorrow at 3 PM.',
            type: MessageType.text,
            attachmentUrls: [],
            timestamp: now.subtract(Duration(hours: 5)),
            isRead: true,
            conversationId: 'conv_2',
          ),
        ],
        createdAt: now.subtract(Duration(days: 2)),
        updatedAt: now.subtract(Duration(hours: 5)),
        lastMessage:
            'Don\'t forget about the parent-teacher meeting tomorrow at 3 PM.',
        lastMessageSenderId: 'parent_1',
        lastMessageTimestamp: now.subtract(Duration(hours: 5)),
      ),
    ];
  }
}
