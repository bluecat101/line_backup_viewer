import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/chat_data.dart';
import 'chat_room_view.dart';
import 'search_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final List<ChatRoomData> _rooms = [];
  bool _isLoading = false;

  Future<void> _importJsonFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      allowMultiple: true,
    );

    if (result != null) {
      setState(() => _isLoading = true);
      for (var fileInfo in result.files) {
        if (fileInfo.path != null) {
          final file = File(fileInfo.path!);
          final jsonString = await file.readAsString(encoding: utf8);
          final List<dynamic> localJson = json.decode(jsonString);
          
          final dateGroups = localJson.map((j) => DateGroup.fromJson(j)).toList();
          final roomName = fileInfo.name.replaceAll('.json', '');

          _rooms.removeWhere((r) => r.roomName == roomName);
          _rooms.add(ChatRoomData(roomName: roomName, dateGroups: dateGroups));
        }
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('LINEトークビューア'),
        actions: [
          if (_rooms.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SearchView(rooms: _rooms)),
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF06C755)))
          : _rooms.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder_open, size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('Pythonで変換したJSONファイルを選択してください'),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _importJsonFile,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF06C755), foregroundColor: Colors.white),
                        child: const Text('JSONファイルを選択'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _rooms.length,
                  itemBuilder: (context, index) {
                    final room = _rooms[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text(room.roomName.isNotEmpty ? room.roomName[0] : '？')),
                      title: Text(room.roomName),
                      subtitle: Text('トーク履歴: ${room.dateGroups.length}日分'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ChatRoomView(room: room)),
                        );
                      },
                    );
                  },
                ),
      floatingActionButton: _rooms.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF06C755),
              onPressed: _importJsonFile,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}
