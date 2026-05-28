class ChatRoomData {
  final String roomName;
  final List<DateGroup> dateGroups;

  ChatRoomData({required this.roomName, required this.dateGroups});
}

class DateGroup {
  final String date;
  final List<MessageItem> messages;

  DateGroup({required this.date, required this.messages});

  factory DateGroup.fromJson(Map<String, dynamic> json) {
    var list = json['messages'] as List;
    List<MessageItem> msgList =
        list.map((i) => MessageItem.fromJson(i)).toList();
    return DateGroup(date: json['date'] as String, messages: msgList);
  }
}

class MessageItem {
  final String time;
  final String sender;
  final String content;
  final bool isMe;

  MessageItem({
    required this.time,
    required this.sender,
    required this.content,
    required this.isMe,
  });

  factory MessageItem.fromJson(Map<String, dynamic> json) {
    final senderName = json['sender'] as String;

    // 💡 環境変数から「MY_NAME」を取得。設定がなければデフォルトで「自分」にする
    const myEnvName = String.fromEnvironment('MY_NAME', defaultValue: '自分');

    return MessageItem(
      time: json['time'] as String,
      sender: senderName,
      content: json['content'] as String,
      // 「自分」または環境変数で指定した名前なら右側（isMe）にする
      isMe: senderName == '自分' || senderName == myEnvName,
    );
  }
}
