import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/message.dart';
import '../providers/message_provider.dart';

class MessagingScreen extends StatefulWidget {
  const MessagingScreen({super.key});

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedConversationId = '';
  final String _currentUserId =
      'user123'; // This would come from auth provider in real app
  final String _currentUserName =
      'Current User'; // This would come from auth provider in real app

  @override
  void initState() {
    super.initState();
    // Load conversations when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final messageProvider = Provider.of<MessageProvider>(
        context,
        listen: false,
      );
      messageProvider.loadConversationsForUser(_currentUserId);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    // TODO: Implement send message functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Send message functionality to be implemented'),
      ),
    );

    // Clear the text field
    _messageController.clear();
  }

  void _startNewConversation() {
    // TODO: Implement start new conversation functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Start new conversation functionality to be implemented'),
      ),
    );
  }

  void _viewConversation(Conversation conversation) {
    setState(() {
      _selectedConversationId = conversation.id;
    });

    // Load messages for this conversation
    final messageProvider = Provider.of<MessageProvider>(
      context,
      listen: false,
    );
    messageProvider.loadMessagesForConversation(conversation.id);

    // Scroll to bottom of messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _backToConversations() {
    setState(() {
      _selectedConversationId = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedConversationId.isEmpty
              ? 'Messages'
              : 'Chat with ${_getOtherParticipantName()}',
        ),
        leading: _selectedConversationId.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _backToConversations,
              ),
        actions: [
          if (_selectedConversationId.isEmpty)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _startNewConversation,
            ),
        ],
      ),
      body: Consumer<MessageProvider>(
        builder: (context, messageProvider, child) {
          if (_selectedConversationId.isEmpty) {
            // Show conversation list
            return _buildConversationList(messageProvider);
          } else {
            // Show message thread
            return _buildMessageThread(messageProvider);
          }
        },
      ),
    );
  }

  Widget _buildConversationList(MessageProvider messageProvider) {
    if (messageProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (messageProvider.conversations.isEmpty) {
      return const Center(
        child: Text(
          'No conversations yet. Start a new conversation!',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        messageProvider.loadConversationsForUser(_currentUserId);
      },
      child: ListView.builder(
        itemCount: messageProvider.conversations.length,
        itemBuilder: (context, index) {
          final conversation = messageProvider.conversations[index];
          final otherParticipantName = conversation.getOtherParticipantName(
            _currentUserId,
          );
          final unreadCount = conversation.getUnreadMessageCount(
            _currentUserId,
          );

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(otherParticipantName.substring(0, 1)),
              ),
              title: Text(
                otherParticipantName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                conversation.lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _formatTimestamp(conversation.lastMessageTimestamp),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (unreadCount > 0)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              onTap: () => _viewConversation(conversation),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageThread(MessageProvider messageProvider) {
    if (messageProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Messages list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: messageProvider.messages.length,
            itemBuilder: (context, index) {
              final message = messageProvider.messages[index];
              final isMe = message.senderId == _currentUserId;

              return Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
                child: Row(
                  mainAxisAlignment: isMe
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    if (!isMe)
                      CircleAvatar(
                        radius: 16,
                        child: Text(message.senderName.substring(0, 1)),
                      ),
                    const SizedBox(width: 8),
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe ? Colors.blue[100] : Colors.grey[300],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isMe)
                            Text(
                              message.senderName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          Text(
                            message.content,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message.formattedTimestamp,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isMe)
                      CircleAvatar(
                        radius: 16,
                        child: Text(message.senderName.substring(0, 1)),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        // Message input
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _sendMessage,
                color: Colors.blue,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Helper method to get other participant name
  String _getOtherParticipantName() {
    final messageProvider = Provider.of<MessageProvider>(
      context,
      listen: false,
    );
    final conversation = messageProvider.conversations.firstWhere(
      (conv) => conv.id == _selectedConversationId,
      orElse: () => Conversation(
        id: '',
        participant1Id: '',
        participant1Name: '',
        participant2Id: '',
        participant2Name: '',
        messages: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        lastMessage: '',
        lastMessageSenderId: '',
        lastMessageTimestamp: DateTime.now(),
      ),
    );
    return conversation.getOtherParticipantName(_currentUserId);
  }

  // Helper method to format timestamp
  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today - show time only
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else {
      // Older - show date
      return '${timestamp.day}/${timestamp.month}';
    }
  }
}
