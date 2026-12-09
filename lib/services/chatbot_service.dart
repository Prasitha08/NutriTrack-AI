
import 'package:firebase_ai/firebase_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatbotService {
  late final GenerativeModel _model;
  ChatSession? _chat;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _systemPrompt =
      'You are NutriTrack AI, a friendly nutrition assistant. '
      'Help users understand calories, protein, carbohydrates, '
      'fat, fiber, healthy food choices, hydration and balanced meals. '
      'Use simple English and clear explanations. '
      'Use Markdown formatting in every response. '
      'Organize longer answers using bold headings, numbered topics, '
      'and bullet points. Keep paragraphs short and readable. '
      'When discussing nutrition, explain that values are estimates. '
      'Never diagnose diseases or prescribe medicines. '
      'Recommend consulting a qualified healthcare professional '
      'for personal medical or dietary concerns. '
      'Politely guide unrelated questions back to nutrition.';

  ChatbotService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(_systemPrompt),
    );

    _startNewChat();
  }

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception(
        'Please log in to use NutriTrack AI.',
      );
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>>
      get _messagesCollection {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('chat_messages');
  }

  void _startNewChat() {
    _chat = _model.startChat();
  }

  // LOAD SAVED CHAT HISTORY

  Future<List<Map<String, dynamic>>> loadMessages() async {
    try {
      final snapshot = await _messagesCollection
          .orderBy('createdAt')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();

        return {
          'id': doc.id,
          'text': data['text'] as String? ?? '',
          'isUser': data['isUser'] as bool? ?? false,
          'edited': data['edited'] as bool? ?? false,
        };
      }).toList();
    } catch (e) {
      throw Exception(
        'Unable to load chat history: $e',
      );
    }
  }

  // SAVE MESSAGE

  Future<String> saveMessage({
    required String text,
    required bool isUser,
  }) async {
    final doc = await _messagesCollection.add({
      'text': text,
      'isUser': isUser,
      'edited': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  // EDIT SAVED MESSAGE

  Future<void> updateMessage({
    required String messageId,
    required String newText,
  }) async {
    await _messagesCollection.doc(messageId).update({
      'text': newText,
      'edited': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // SEND MESSAGE TO GEMINI

  Future<String> sendMessage(String message) async {
    final text = message.trim();

    if (text.isEmpty) {
      throw Exception('Please enter a message.');
    }

    try {
      _chat ??= _model.startChat();

      final response = await _chat!.sendMessage(
        Content.text(text),
      );

      final answer = response.text?.trim();

      if (answer == null || answer.isEmpty) {
        throw Exception('No response received.');
      }

      return answer;
    } catch (e) {
      throw Exception(
        'Unable to get a response. Please check your internet connection.',
      );
    }
  }

  // EDIT QUESTION AND REGENERATE AI RESPONSE

  Future<String> regenerateEditedMessage({
    required String messageId,
    required String newText,
  }) async {
    final editedText = newText.trim();

    if (editedText.isEmpty) {
      throw Exception('Please enter a valid question.');
    }

    try {
      // Get existing conversation.
      final snapshot = await _messagesCollection
          .orderBy('createdAt')
          .get();

      final docs = snapshot.docs;

      final editedIndex = docs.indexWhere(
        (doc) => doc.id == messageId,
      );

      if (editedIndex == -1) {
        throw Exception('Message not found.');
      }

      final selectedData = docs[editedIndex].data();

      if (selectedData['isUser'] != true) {
        throw Exception(
          'Only your own messages can be edited.',
        );
      }

      // Restore conversation before the edited question.
      final history = <Content>[];

      for (int i = 0; i < editedIndex; i++) {
        final data = docs[i].data();

        final previousText =
            data['text'] as String? ?? '';

        final isUser =
            data['isUser'] as bool? ?? false;

        if (previousText.trim().isEmpty) continue;

        if (isUser) {
          history.add(
            Content.text(previousText),
          );
        } else {
          history.add(
            Content.model([
              TextPart(previousText),
            ]),
          );
        }
      }

      // Start Gemini with previous conversation.
      _chat = _model.startChat(
        history: history,
      );

      // Generate a fresh answer.
      final response = await _chat!.sendMessage(
        Content.text(editedText),
      );

      final answer = response.text?.trim();

      if (answer == null || answer.isEmpty) {
        throw Exception(
          'Gemini did not return a response.',
        );
      }

      // Save the edited question and new answer.
      // Remove outdated messages after the edited question.
      final batch = _firestore.batch();

      batch.update(
        docs[editedIndex].reference,
        {
          'text': editedText,
          'edited': true,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );

      for (int i = editedIndex + 1;
          i < docs.length;
          i++) {
        batch.delete(docs[i].reference);
      }

      final answerDocument = _messagesCollection.doc();

      batch.set(answerDocument, {
        'text': answer,
        'isUser': false,
        'edited': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      return answer;
    } catch (e) {
      throw Exception(
        'Unable to regenerate the answer: $e',
      );
    }
  }

  // CLEAR CHAT HISTORY

  Future<void> clearChat() async {
    try {
      final snapshot = await _messagesCollection.get();

      // Firestore batches support up to 500 writes.
      for (var i = 0; i < snapshot.docs.length; i += 450) {
        final batch = _firestore.batch();

        final end = (i + 450 < snapshot.docs.length)
            ? i + 450
            : snapshot.docs.length;

        for (final doc in snapshot.docs.sublist(i, end)) {
          batch.delete(doc.reference);
        }

        await batch.commit();
      }

      _startNewChat();
    } catch (e) {
      throw Exception(
        'Unable to clear chat history: $e',
      );
    }
  }
}
