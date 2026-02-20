import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final User currentUser;
  final ChatUser otherUser;

  const ChatScreen({
    Key? key,
    required this.currentUser,
    required this.otherUser,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;
  bool _isBlocked = false;
  late AnimationController _sendButtonController;
  late Animation<double> _sendButtonAnimation;

  String get _chatId {
    final ids = [widget.currentUser.uid, widget.otherUser.uid]..sort();
    return ids.join('_');
  }

  // Check if the user is blocked
  Future<void> _checkIfBlocked() async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentUser.uid);
    final doc = await docRef.get();
    final blockedUsers = List<String>.from(doc['blockedUsers'] ?? []);

    setState(() {
      _isBlocked = blockedUsers.contains(widget.otherUser.uid);
    });
  }

  // Block the other user
  void _blockUser() async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentUser.uid);
    final doc = await docRef.get();

    // Add the other user to the blocked list
    List<String> blockedUsers = List<String>.from(doc['blockedUsers'] ?? []);
    if (!blockedUsers.contains(widget.otherUser.uid)) {
      blockedUsers.add(widget.otherUser.uid);
      await docRef.update({
        'blockedUsers': blockedUsers,
      });

      setState(() {
        _isBlocked = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("You have blocked ${widget.otherUser.name}.")),
      );
    }
  }

  // Unblock the other user
  void _unblockUser() async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentUser.uid);
    final doc = await docRef.get();

    // Remove the other user from the blocked list
    List<String> blockedUsers = List<String>.from(doc['blockedUsers'] ?? []);
    blockedUsers.remove(widget.otherUser.uid);
    await docRef.update({
      'blockedUsers': blockedUsers,
    });

    setState(() {
      _isBlocked = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("You have unblocked ${widget.otherUser.name}.")),
    );
  }

  // Send a message
  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _isBlocked) return;

    setState(() {
      _isSending = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(_chatId)
          .collection('messages')
          .add({
        'senderId': widget.currentUser.uid,
        'content': _messageController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      _messageController.clear();
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  // Delete a message
  Future<void> _deleteMessage(String messageId) async {
    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(_chatId)
          .collection('messages')
          .doc(messageId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Message deleted")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete message: $e")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _checkIfBlocked(); // Check if the user is blocked
    _sendButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _sendButtonAnimation =
        Tween<double>(begin: 1.0, end: 0.85).animate(CurvedAnimation(
      parent: _sendButtonController,
      curve: Curves.easeInOut,
    ));

    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _sendButtonController.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue[200],
              child: Text(
                widget.otherUser.name[0].toUpperCase(),
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Text(widget.otherUser.name,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (BuildContext context) {
                  return ListView(
                    children: [
                      ListTile(
                        title: Text(_isBlocked ? 'Unblock User' : 'Block User'),
                        onTap: () {
                          if (_isBlocked) {
                            _unblockUser();
                          } else {
                            _blockUser();
                          }
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(_chatId)
                  .collection('messages')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs.map((doc) {
                  return ChatMessage.fromMap(
                      doc.id, doc.data() as Map<String, dynamic>);
                }).toList();

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == widget.currentUser.uid;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: GestureDetector(
                          onLongPress: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text('Delete Message'),
                                content: Text(
                                    'Are you sure you want to delete this message?'),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      _deleteMessage(message.id);
                                      Navigator.pop(context);
                                    },
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Card(
                            elevation: 8,
                            shadowColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            color: isMe ? Colors.blue[400] : Colors.grey[300],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 16),
                              child: Column(
                                crossAxisAlignment: isMe
                                    ? CrossAxisAlignment.end
                                    : CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    message.content,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    DateFormat.jm().format(message.timestamp),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isMe
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.blueAccent.withOpacity(0.1),
                          Colors.blue.withOpacity(0.3),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.camera_alt, color: Colors.grey[600]),
                          onPressed: () {
                            // Add functionality for camera
                          },
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Type a message...',
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.image, color: Colors.grey[600]),
                          onPressed: () {
                            // Add functionality for image selection
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _isSending || _isBlocked ? null : _sendMessage,
                  child: ScaleTransition(
                    scale: _sendButtonAnimation,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _isSending || _isBlocked
                            ? Colors.grey
                            : Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: _isSending
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.send,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
