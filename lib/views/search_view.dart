import 'package:flutter/material.dart';
import '../models/chat_data.dart';
import 'chat_room_view.dart';

class SearchView extends StatefulWidget {
  final List<ChatRoomData> rooms;
  final String? targetRoomName;
  final List<ChatRowItem>? flatItemsForRoom; // 追加：トーク内検索のとき、部屋のフラットリストを受け取る

  const SearchView({
    super.key,
    required this.rooms,
    this.targetRoomName,
    this.flatItemsForRoom,
  });

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  String _query = '';

  List<Map<String, dynamic>> get _results {
    if (_query.trim().isEmpty) return [];
    List<Map<String, dynamic>> list = [];

    final targetRooms = widget.targetRoomName != null
        ? widget.rooms.where((r) => r.roomName == widget.targetRoomName)
        : widget.rooms;

    for (var room in targetRooms) {
      // トーク内検索（flatItemsForRoomがある場合）は、そのフラットインデックスを直接探す
      if (widget.flatItemsForRoom != null) {
        for (int i = 0; i < widget.flatItemsForRoom!.length; i++) {
          final item = widget.flatItemsForRoom![i];
          if (item is MessageRowItem && item.message.content.contains(_query)) {
            // 日付を遡って取得
            String itemDate = '';
            for (int j = i; j < widget.flatItemsForRoom!.length; j++) {
              if (widget.flatItemsForRoom![j] is DateHeaderItem) {
                itemDate = (widget.flatItemsForRoom![j] as DateHeaderItem).date;
                break;
              }
            }
            list.add({
              'room': room,
              'flatIndex': i, // 正確な1次元インデックス
              'date': itemDate,
              'msg': item.message,
            });
          }
        }
      } else {
        // 全体検索の場合は、遷移後に相手側でフラット化されるため、メッセージオブジェクトの一致で探すなどの簡易対応
        // ここでは便宜上、暫定的に計算
        final reversedGroups = room.dateGroups.reversed.toList();
        int dynamicFlatIndex = 0;
        for (var group in reversedGroups) {
          dynamicFlatIndex++; // ヘッダー分
          for (var msg in group.messages) {
            if (msg.content.contains(_query)) {
              list.add({
                'room': room,
                'flatIndex': dynamicFlatIndex,
                'date': group.date,
                'msg': msg,
              });
            }
            dynamicFlatIndex++;
          }
        }
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isRoomSearch = widget.targetRoomName != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: isRoomSearch
                ? '${widget.targetRoomName} 内を検索...'
                : 'すべてのトークから検索...',
            hintStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: (text) => setState(() => _query = text),
        ),
      ),
      body: _results.isEmpty
          ? Center(
              child: Text(
                _query.isEmpty ? 'キーワードを入力してください' : '一致するメッセージが見つかりません',
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            )
          : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final item = _results[index];
                final ChatRoomData room = item['room'];
                final MessageItem msg = item['msg'];
                final int flatIdx = item['flatIndex'];

                return Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(vertical: 1),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF06C755).withOpacity(0.1),
                      child: Text(
                        isRoomSearch
                            ? (msg.sender.isNotEmpty ? msg.sender[0] : '？')
                            : room.roomName[0],
                        style: const TextStyle(
                            color: Color(0xFF06C755),
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            isRoomSearch ? msg.sender : room.roomName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${item['date']} ${msg.time}',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        msg.content,
                        style: const TextStyle(
                            color: Colors.black87, fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    onTap: () {
                      if (isRoomSearch) {
                        Navigator.pop(context, flatIdx);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatRoomView(
                                room: room, initialScrollToIndex: flatIdx),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
