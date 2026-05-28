import 'package:flutter/material.dart';
import '../models/chat_data.dart';

class ChatRoomView extends StatelessWidget {
  final ChatRoomData room;
  const ChatRoomView({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7494C4),
      appBar: AppBar(title: Text(room.roomName)),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: room.dateGroups.length,
        itemBuilder: (context, index) {
          final group = room.dateGroups[index];
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                child: Text(group.date, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              ...group.messages.map((msg) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!msg.isMe) ...[
                      CircleAvatar(radius: 16, child: Text(msg.sender.isNotEmpty ? msg.sender[0] : '？')),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Column(
                        crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          if (!msg.isMe) Text(msg.sender, style: const TextStyle(fontSize: 11, color: Colors.white70)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (msg.isMe) Text(msg.time, style: const TextStyle(fontSize: 10, color: Colors.white70)),
                              if (msg.isMe) const SizedBox(width: 4),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: msg.isMe ? const Color(0xFF85E249) : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(msg.content, style: const TextStyle(color: Colors.black87, fontSize: 15)),
                                ),
                              ),
                              if (!msg.isMe) const SizedBox(width: 4),
                              if (!msg.isMe) Text(msg.time, style: const TextStyle(fontSize: 10, color: Colors.white70)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ],
          );
        },
      ),
    );
  }
}
