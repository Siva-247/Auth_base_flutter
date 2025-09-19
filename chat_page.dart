import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final _supabase = Supabase.instance.client;
  final _messageController = TextEditingController();
  String selectedUser = 'Priya'; // Default chat user
  final List<String> users = ['Priya', 'Siva', 'Rithvi'];

  @override
  Widget build(BuildContext context) {
    final currentUser = _supabase.auth.currentUser;

    // ✅ Prevent null user
    if (currentUser == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'User not logged in.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with $selectedUser'),
        backgroundColor: Colors.grey[850],
      ),
      backgroundColor: Colors.grey[900],
      body: Column(
        children: [
          // Horizontal user chips
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      user,
                      style: const TextStyle(color: Colors.white),
                    ),
                    selectedColor: Colors.deepPurple,
                    selected: selectedUser == user,
                    onSelected: (_) {
                      setState(() {
                        selectedUser = user;
                      });
                    },
                    backgroundColor: Colors.grey[700],
                  ),
                );
              },
            ),
          ),

          const Divider(color: Colors.white54),

          // ✅ Real-time message stream without `.or()`
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('messages')
                  .stream(primaryKey: ['id'])
                  .order('created_at'), // ✅ Only allowed method
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                // ✅ Filter manually in Dart
                final messages = snapshot.data!
                    .where(
                      (msg) =>
                          (msg['sender'] == currentUser.email &&
                              msg['receiver'] == selectedUser) ||
                          (msg['receiver'] == currentUser.email &&
                              msg['sender'] == selectedUser),
                    )
                    .toList();

                return ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message['sender'] == currentUser.email;

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.deepPurple : Colors.grey[700],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          message['message'],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Message input field
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.grey[800],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () async {
                    final text = _messageController.text.trim();
                    if (text.isEmpty) return;

                    try {
                      // Insert user's message
                      await _supabase.from('messages').insert({
                        'sender': currentUser.email,
                        'receiver': selectedUser,
                        'message': text,
                        'created_at': DateTime.now().toIso8601String(),
                      });

                      _messageController.clear();

                      // Simulated bot reply
                      await Future.delayed(const Duration(seconds: 1));

                      String botReply = 'I didn\'t understand that.';
                      if (text.toLowerCase().contains('hello')) {
                        botReply = 'Hi there!';
                      } else if (text.toLowerCase().contains('how are you')) {
                        botReply = 'I\'m good, thanks for asking!';
                      } else if (text.toLowerCase().contains(
                        'what are you doing',
                      )) {
                        botReply = 'ust chatting with you👋';
                      } else if (text.toLowerCase().contains('bye')) {
                        botReply = 'Goodbye! 👋';
                      }

                      await _supabase.from('messages').insert({
                        'sender': selectedUser,
                        'receiver': currentUser.email,
                        'message': botReply,
                        'created_at': DateTime.now().toIso8601String(),
                      });
                    } catch (e) {
                      print('Send error: $e');
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
