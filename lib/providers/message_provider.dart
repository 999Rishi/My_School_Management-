import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/message_service.dart';

class MessageProvider with ChangeNotifier {
  final MessageService _messageService = MessageService();
  List<Conversation> _conversations = [];
  List<Message> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Conversation> get conversations => _conversations;
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all conversations for a user
  Future<void> loadConversationsForUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _messageService.getConversationsForUser(userId).listen((
        conversationList,
      ) {
        _conversations = conversationList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load conversations.';
      notifyListeners();
    }
  }

  // Load messages for a conversation
  Future<void> loadMessagesForConversation(String conversationId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _messageService.getMessagesForConversation(conversationId).listen((
        messageList,
      ) {
        _messages = messageList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load messages.';
      notifyListeners();
    }
  }

  // Send a new message
  Future<bool> sendMessage(Message message) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _messageService.sendMessage(message);
      _isLoading = false;
      notifyListeners();

      // Refresh the conversation and messages after sending
      if (id != null && message.conversationId != null) {
        await loadMessagesForConversation(message.conversationId!);
        // Also refresh conversations to update last message
        // We would need the user ID here, but for now we'll just notify
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to send message.';
      notifyListeners();
      return false;
    }
  }

  // Start a new conversation
  Future<String?> startConversation(Conversation conversation) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _messageService.startConversation(conversation);
      _isLoading = false;
      notifyListeners();

      // Refresh the conversation list after starting a new one
      if (id != null) {
        // We would need the user ID here to refresh conversations
        // For now, we'll just notify listeners
      }

      return id;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to start conversation.';
      notifyListeners();
      return null;
    }
  }

  // Mark messages as read
  Future<bool> markMessagesAsRead(String conversationId, String userId) async {
    try {
      bool success = await _messageService.markMessagesAsRead(
        conversationId,
        userId,
      );
      if (success) {
        // Refresh the messages and conversations to show updated read status
        await loadMessagesForConversation(conversationId);
        // Also refresh conversations for the user
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
