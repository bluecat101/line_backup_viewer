import 'package:flutter/material.dart';
import '../models/chat_data.dart';
import 'search_view.dart';

// ListViewの各行に並べるための共通型
abstract class ChatRowItem {}

class DateHeaderItem extends ChatRowItem {
  final String date;
  DateHeaderItem(this.date);
}

class MessageRowItem extends ChatRowItem {
  final MessageItem message;
  MessageRowItem(this.message);
}

class ChatRoomView extends StatefulWidget {
  final ChatRoomData room;
  final int? initialScrollToIndex; // 全体検索からの遷移用（現在はフラットなインデックスが渡る）

  const ChatRoomView({
    super.key,
    required this.room,
    this.initialScrollToIndex,
  });

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final ScrollController _scrollController = ScrollController();
  final List<ChatRowItem> _flatItems = [];

  @override
  void initState() {
    super.initState();
    _buildFlatItems();

    // 画面描画後に指定位置へ正確にジャンプ
    if (widget.initialScrollToIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(widget.initialScrollToIndex!);
      });
    }
  }

  // 階層構造のデータを、下から上（古いものから新しいもの）の1次元リストに平坦化する
  void _buildFlatItems() {
    // reverse: true にするため、古い日付から順に処理
    for (var group in widget.room.dateGroups) {
      // 1. まず日付ヘッダーを入れる
      _flatItems.add(DateHeaderItem(group.date));
      // 2. その日のメッセージを順に入れる
      for (var msg in group.messages) {
        _flatItems.add(MessageRowItem(msg));
      }
    }
    // reverse: true 用に、リスト全体を完全にひっくり返す
    // これにより、[0]が最新のメッセージ、最後が最古の日付ヘッダーになる
    _flatItems.addAll(_flatItems.reversed.toList());
    _flatItems.removeRange(0, _flatItems.length ~/ 2); // 重複分の削除
  }

  // 指定されたメッセージのインデックスまでスクロール
  void _scrollToIndex(int index) {
    if (!_scrollController.hasClients) return;

    // 1項目あたりの平均的な高さを計算（メッセージの長さによって可変ですが、前より圧倒的に正確になります）
    // reverse: true なので、インデックスがそのまま下からの距離になります
    double targetOffset = 0.0;
    for (int i = 0; i < index; i++) {
      if (_flatItems[i] is DateHeaderItem) {
        targetOffset += 48.0; // 日付ヘッダーのおおよその高さ
      } else {
        final msgItem = (_flatItems[i] as MessageRowItem).message;
        // 文字数に応じて高さを少し動的にシミュレート
        int lines = (msgItem.content.length / 20).ceil();
        targetOffset += 45.0 + (lines * 18.0);
      }
    }

    if (targetOffset > _scrollController.position.maxScrollExtent) {
      targetOffset = _scrollController.position.maxScrollExtent;
    }

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7494C4),
      appBar: AppBar(
        title: Text(widget.room.roomName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              // 検索画面へ遷移（検索側もこの部屋のインデックスを返せるようにSearchView側で対応します）
              final targetIndex = await Navigator.push<int>(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchView(
                    rooms: [widget.room],
                    targetRoomName: widget.room.roomName,
                    flatItemsForRoom: _flatItems, // フラット化したリストを渡す
                  ),
                ),
              );

              if (targetIndex != null) {
                _scrollToIndex(targetIndex);
              }
            },
          ),
        ],
      ),
      body: ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _flatItems.length,
        itemBuilder: (context, index) {
          final item = _flatItems[index];

          // 日付ヘッダーの描画
          if (item is DateHeaderItem) {
            return Container(
              alignment: Alignment.center,
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.date,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
            );
          }

          // メッセージの描画
          final msg = (item as MessageRowItem).message;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment:
                  msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!msg.isMe) ...[
                  CircleAvatar(
                    radius: 16,
                    child: Text(msg.sender.isNotEmpty ? msg.sender[0] : '？'),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Column(
                    crossAxisAlignment: msg.isMe
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      if (!msg.isMe)
                        Text(msg.sender,
                            style: const TextStyle(
                                fontSize: 11, color: Colors.white70)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (msg.isMe)
                            Text(msg.time,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.white70)),
                          if (msg.isMe) const SizedBox(width: 4),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: msg.isMe
                                    ? const Color(0xFF85E249)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(msg.content,
                                  style: const TextStyle(
                                      color: Colors.black87, fontSize: 15)),
                            ),
                          ),
                          if (!msg.isMe) const SizedBox(width: 4),
                          if (!msg.isMe)
                            Text(msg.time,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
