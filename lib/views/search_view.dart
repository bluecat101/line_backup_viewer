import 'package:flutter/material.dart';
import '../models/chat_data.dart';

class SearchView extends StatefulWidget {
  final List<ChatRoomData> rooms;
  const SearchView({super.key, required this.rooms});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  String _query = '';
  
  List<Map<String, dynamic>> get _results {
    if (_query.trim().isEmpty) return [];
    List<Map<String, dynamic>> list = [];
    
    for (var room in widget.rooms) {
      for (var group in room.dateGroups) {
        for (var msg in group.messages) {
          if (msg.content.contains(_query)) {
            list.add({
              'roomName': room.roomName,
              'date': group.date,
              'msg': msg,
            });
          }
        }
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: '全トークから検索...', hintStyle: TextStyle(color: Colors.white70), border: InputBorder.none),
          onChanged: (text) => setState(() => _query = text),
        ),
      ),
      body: _results.isEmpty
          ? Center(child: Text(_query.isEmpty ? 'キーワードを入力してください' : '見つかりませんでした', style: const TextStyle(color: Colors.grey)))
          : ListView.separated(
              itemCount: _results.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _results[index];
                final MessageItem msg = item['msg'];
                return ListTile(
                  title: Text(msg.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${item['roomName']} | ${item['date']} ${msg.time} [${msg.sender}]', style: const TextStyle(fontSize: 11)),
                );
              },
            ),
    );
  }
}
