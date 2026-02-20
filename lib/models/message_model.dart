import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final Map<String, String> reactions; // Reactions field
  final List<String> readBy;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.reactions,
    required this.readBy,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    // Extract the timestamp
    Timestamp? timestamp = data['timestamp'];
    
    // Convert timestamp to DateTime, defaulting to current time if null
    return ChatMessage(
      id: id,
      senderId: data['senderId'] ?? '',
      content: data['content'] ?? '',
      timestamp: timestamp?.toDate() ?? DateTime.now(),
      // Safely handle the reactions field (initialize empty if null)
      reactions: Map<String, String>.from(data['reactions'] ?? {}),
      readBy: List<String>.from(data['readBy'] ?? []),
    );
  }

  // Function to check the read status of a message
  bool get isRead => readBy.contains(senderId);

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'content': content,
      'timestamp': timestamp,
      'reactions': reactions,
      'readBy': readBy,
    };
  }
}
