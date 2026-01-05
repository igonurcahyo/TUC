import 'dart:convert';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatStorageService {
  // Singleton pattern
  static final ChatStorageService _instance = ChatStorageService._internal();
  factory ChatStorageService() => _instance;
  ChatStorageService._internal();

  static const String _messagesKey = 'chat_messages';
  static const int _maxMessages = 200; // Limit stored messages

  /// Save messages to local storage
  Future<void> saveMessages(List<Message> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Limit number of messages to save
      final messagesToSave = messages.length > _maxMessages
          ? messages.sublist(0, _maxMessages)
          : messages;

      // Convert messages to JSON - simple approach
      final List<Map<String, dynamic>> jsonMessages = [];
      
      for (final message in messagesToSave) {
        if (message is TextMessage) {
          jsonMessages.add({
            'type': 'text',
            'id': message.id.toString(),
            'authorId': message.authorId.toString(),
            'createdAt': message.createdAt?.toIso8601String(),
            'text': message.text,
          });
        } else if (message is SystemMessage) {
          jsonMessages.add({
            'type': 'system',
            'id': message.id.toString(),
            'authorId': message.authorId.toString(),
            'createdAt': message.createdAt?.toIso8601String(),
            'text': message.text,
          });
        }
      }

      // Save to SharedPreferences
      await prefs.setString(_messagesKey, jsonEncode(jsonMessages));
    } catch (e) {
      print('Error saving messages: $e');
      // Don't throw error, just log it
    }
  }

  /// Load messages from local storage
  Future<List<Message>> loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? messagesJson = prefs.getString(_messagesKey);

      if (messagesJson == null || messagesJson.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(messagesJson);
      final List<Message> messages = [];

      for (final json in jsonList) {
        final map = json as Map<String, dynamic>;
        final type = map['type'] as String;
        final id = map['id'] as String;
        final authorId = map['authorId'] as String;
        final createdAtStr = map['createdAt'] as String?;
        final createdAt = createdAtStr != null ? DateTime.parse(createdAtStr) : null;

        if (type == 'text') {
          messages.add(Message.text(
            id: id,
            authorId: authorId,
            createdAt: createdAt,
            text: map['text'] as String,
          ));
        } else if (type == 'system') {
          messages.add(Message.system(
            id: id,
            authorId: authorId,
            createdAt: createdAt,
            text: map['text'] as String,
          ));
        }
      }

      return messages;
    } catch (e) {
      print('Error loading messages: $e');
      return [];
    }
  }

  /// Clear all messages from storage
  Future<void> clearMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_messagesKey);
    } catch (e) {
      print('Error clearing messages: $e');
    }
  }
}
