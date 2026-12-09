
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../services/chatbot_service.dart';

const Color chatDarkGreen = Color(0xFF145C42);
const Color chatGreen = Color(0xFF239B68);
const Color chatLightGreen = Color(0xFFE8F5EC);
const Color chatBackground = Color(0xFFF5F9F4);
const Color chatText = Color(0xFF19352A);

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with SingleTickerProviderStateMixin {
  final ChatbotService _chatbotService = ChatbotService();

  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  final List<Map<String, dynamic>> _messages = [];

  late AnimationController _typingController;

  bool _isLoading = false;
  bool _isLoadingHistory = true;

  final List<String> _suggestions = [
    'How much protein do I need?',
    'Suggest a healthy breakfast',
    'Benefits of drinking water?',
    'Healthy alternatives to rice?',
    'How can I eat more fiber?',
    'Suggest a balanced dinner',
  ];

  @override
  void initState() {
    super.initState();

    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _loadChatHistory();
  }

  // LOAD CHAT HISTORY

  Future<void> _loadChatHistory() async {
    try {
      final history = await _chatbotService.loadMessages();

      if (!mounted) return;

      setState(() {
        _messages.clear();

        if (history.isEmpty) {
          _addWelcomeMessage();
        } else {
          _messages.addAll(history);
        }

        _isLoadingHistory = false;
      });

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingHistory = false;
        _addWelcomeMessage();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to load chat history. Please try again.',
          ),
        ),
      );
    }
  }

  void _addWelcomeMessage() {
    _messages.add({
      'id': null,
      'text':
          'Hello! 👋 Welcome to **NutriTrack AI**.\n\n'
          'I can help you with:\n\n'
          '- Calories and nutrition\n'
          '- Healthy food choices\n'
          '- Meal planning and recipes\n'
          '- Protein, carbohydrates and fiber\n'
          '- Daily hydration\n\n'
          'What would you like to know today?',
      'isUser': false,
      'edited': false,
    });
  }

  // SEND MESSAGE

  Future<void> _sendMessage([String? suggestedMessage]) async {
    final message =
        (suggestedMessage ?? _messageController.text).trim();

    if (message.isEmpty ||
        _isLoading ||
        _isLoadingHistory) {
      return;
    }

    setState(() {
      _messages.add({
        'id': null,
        'text': message,
        'isUser': true,
        'edited': false,
      });

      _isLoading = true;
      _messageController.clear();
    });

    _typingController.repeat();
    _scrollToBottom();

    final userMessageIndex = _messages.length - 1;

    try {
      final userMessageId =
          await _chatbotService.saveMessage(
        text: message,
        isUser: true,
      );

      if (!mounted) return;

      setState(() {
        _messages[userMessageIndex]['id'] = userMessageId;
      });

      final response =
          await _chatbotService.sendMessage(message);

      final aiMessageId =
          await _chatbotService.saveMessage(
        text: response,
        isUser: false,
      );

      if (!mounted) return;

      setState(() {
        _messages.add({
          'id': aiMessageId,
          'text': response,
          'isUser': false,
          'edited': false,
        });

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add({
          'id': null,
          'text':
              'Sorry, something went wrong. Please check your '
              'internet connection and try again.',
          'isUser': false,
          'edited': false,
        });

        _isLoading = false;
      });
    } finally {
      _typingController.stop();
    }

    _scrollToBottom();
  }

  // EDIT QUESTION AND REGENERATE AI RESPONSE

  Future<void> _editMessage(
    String messageId,
    String oldMessage,
  ) async {
    if (_isLoading || _isLoadingHistory) return;

    final controller = TextEditingController(
      text: oldMessage,
    );

    final editedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Edit & Regenerate',
            style: TextStyle(
              color: chatDarkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            minLines: 1,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Edit your question...',
              filled: true,
              fillColor: chatBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: chatDarkGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = controller.text.trim();

                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Regenerate'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (editedText == null ||
        editedText.isEmpty ||
        editedText == oldMessage ||
        !mounted) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _typingController.repeat();
    _scrollToBottom();

    try {
      await _chatbotService.regenerateEditedMessage(
        messageId: messageId,
        newText: editedText,
      );

      final updatedHistory =
          await _chatbotService.loadMessages();

      if (!mounted) return;

      setState(() {
        _messages
          ..clear()
          ..addAll(updatedHistory);

        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'New AI response generated successfully!',
          ),
          backgroundColor: chatDarkGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to regenerate answer: $e',
          ),
        ),
      );
    } finally {
      _typingController.stop();
    }

    _scrollToBottom();
  }

  // SCROLL TO BOTTOM

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  // CLEAR CHAT

  Future<void> _clearChat() async {
    if (_isLoading || _isLoadingHistory) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Clear Chat?',
            style: TextStyle(
              color: chatDarkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'This will permanently delete your saved chat history.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: chatDarkGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await _chatbotService.clearChat();

      if (!mounted) return;

      setState(() {
        _messages.clear();
        _addWelcomeMessage();
      });

      _messageController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Chat history cleared successfully.',
          ),
          backgroundColor: chatDarkGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to clear chat history.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _typingController.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: chatBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: chatDarkGreen,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: chatLightGreen,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: chatDarkGreen,
                size: 25,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NutriTrack AI',
                  style: TextStyle(
                    color: chatDarkGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Nutrition Assistant',
                  style: TextStyle(
                    color: chatGreen,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed:
                _isLoading || _isLoadingHistory
                    ? null
                    : _clearChat,
            icon: const Icon(
              Icons.delete_outline_rounded,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoadingHistory
                ? const Center(
                    child: CircularProgressIndicator(
                      color: chatGreen,
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      20,
                      16,
                      15,
                    ),
                    itemCount:
                        _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isLoading &&
                          index == _messages.length) {
                        return _buildTypingIndicator();
                      }

                      final message = _messages[index];

                      return _buildMessageBubble(
                        message: message['text'] as String,
                        isUser: message['isUser'] as bool,
                        messageId: message['id'] as String?,
                        edited:
                            message['edited'] as bool? ?? false,
                      );
                    },
                  ),
          ),
          if (!_isLoadingHistory &&
              _messages.length == 1 &&
              !_isLoading)
            _buildSuggestions(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  // MESSAGE BUBBLE WITH MARKDOWN FORMATTING

  Widget _buildMessageBubble({
    required String message,
    required bool isUser,
    String? messageId,
    bool edited = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const CircleAvatar(
              radius: 18,
              backgroundColor: chatLightGreen,
              child: Icon(
                Icons.smart_toy_rounded,
                color: chatDarkGreen,
                size: 21,
              ),
            ),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(
                    maxWidth: 650,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: isUser
                        ? chatDarkGreen
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(19),
                      topRight: const Radius.circular(19),
                      bottomLeft: Radius.circular(
                        isUser ? 19 : 5,
                      ),
                      bottomRight: Radius.circular(
                        isUser ? 5 : 19,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 9,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: isUser
                      ? SelectableText(
                          message,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        )
                      : MarkdownBody(
                          data: message,
                          selectable: true,
                          styleSheet: MarkdownStyleSheet(
                            p: const TextStyle(
                              color: chatText,
                              fontSize: 14,
                              height: 1.65,
                            ),
                            h1: const TextStyle(
                              color: chatDarkGreen,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                            h2: const TextStyle(
                              color: chatDarkGreen,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                            h3: const TextStyle(
                              color: chatDarkGreen,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            strong: const TextStyle(
                              color: chatDarkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                            em: const TextStyle(
                              color: chatGreen,
                              fontStyle: FontStyle.italic,
                            ),
                            listBullet: const TextStyle(
                              color: chatGreen,
                              fontSize: 15,
                            ),
                            blockquote: const TextStyle(
                              color: chatText,
                              fontSize: 14,
                              height: 1.5,
                            ),
                            code: const TextStyle(
                              color: chatDarkGreen,
                              backgroundColor: chatLightGreen,
                              fontSize: 13,
                            ),
                            blockSpacing: 12,
                            listIndent: 22,
                          ),
                        ),
                ),
                if (isUser && messageId != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 5,
                      right: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (edited)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: 7,
                            ),
                            child: Text(
                              'Edited',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        InkWell(
                          onTap: _isLoading
                              ? null
                              : () => _editMessage(
                                    messageId,
                                    message,
                                  ),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Edit & Regenerate',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 9),
            const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFDCE9E0),
              child: Icon(
                Icons.person_rounded,
                color: chatDarkGreen,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ANIMATED TYPING INDICATOR

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 17,
            backgroundColor: chatLightGreen,
            child: Icon(
              Icons.smart_toy_rounded,
              color: chatDarkGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 15,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
            ),
            child: AnimatedBuilder(
              animation: _typingController,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (index) {
                    final progress =
                        (_typingController.value *
                                2 *
                                math.pi) -
                            (index * 1.2);

                    final offset =
                        math.sin(progress) * 4;

                    return Transform.translate(
                      offset: Offset(0, -offset),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 3,
                        ),
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: chatGreen.withOpacity(
                            0.5 +
                                (0.5 *
                                    math.sin(progress).abs()),
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // SUGGESTED QUESTIONS

  Widget _buildSuggestions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Explore Nutrition Topics',
            style: TextStyle(
              color: chatDarkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions.map((suggestion) {
              return InkWell(
                onTap: () => _sendMessage(suggestion),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: chatLightGreen,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    suggestion,
                    style: const TextStyle(
                      color: chatDarkGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // MESSAGE INPUT

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        14,
        12,
        14,
        16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 4,
                textCapitalization:
                    TextCapitalization.sentences,
                enabled: !_isLoading && !_isLoadingHistory,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Ask about nutrition...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: chatBackground,
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            SizedBox(
              height: 48,
              width: 48,
              child: ElevatedButton(
                onPressed:
                    _isLoading || _isLoadingHistory
                        ? null
                        : () => _sendMessage(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: chatDarkGreen,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: const Icon(
                  Icons.send_rounded,
                  size: 21,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
