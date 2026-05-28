import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show rootBundle, AssetManifest; // 💡 AssetManifestをインポート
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
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadAllAssetsJson();
  }

  // 最新のFlutter仕様に合わせた自動スキャン処理
  Future<void> _loadAllAssetsJson() async {
    try {
      _rooms.clear();

      // 1. 公式の専用機能を使ってアセットのマニフェストを読み込む
      final AssetManifest assetManifest =
          await AssetManifest.loadFromAssetBundle(rootBundle);

      // 2. 登録されているアセットの一覧から、assets/フォルダ内の.jsonだけを抽出
      final List<String> jsonPaths = assetManifest
          .listAssets()
          .where((String key) =>
              key.startsWith('assets/') && key.endsWith('.json'))
          .toList();

      if (jsonPaths.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'assets/ フォルダ内に .json ファイルが見つかりませんでした。\nファイルの配置や pubspec.yaml を確認してください。';
        });
        return;
      }

      // 3. ループ処理でJSONをすべて読み込む
      for (String path in jsonPaths) {
        final jsonString = await rootBundle.loadString(path);
        final List<dynamic> localJson = json.decode(jsonString);

        final dateGroups = localJson.map((j) => DateGroup.fromJson(j)).toList();

        // パスからファイル名（部屋名）を抽出 (例: "assets/ゆうき.json" -> "ゆうき")
        final roomName = path.split('/').last.replaceAll('.json', '');

        _rooms.add(ChatRoomData(
          roomName: roomName,
          dateGroups: dateGroups,
        ));
      }

      setState(() {
        _isLoading = false;
        _errorMessage = ''; // エラーをクリア
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'assetsからの自動読み込みに失敗しました。\nError: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // UI側のコードは前のままで大丈夫です！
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
                  MaterialPageRoute(
                      builder: (context) =>
                          SearchView(rooms: _rooms)), // 部屋指定なし＝全体検索
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF06C755)))
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(_errorMessage,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center),
                ))
              : ListView.builder(
                  itemCount: _rooms.length,
                  itemBuilder: (context, index) {
                    final room = _rooms[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            const Color(0xFF06C755).withOpacity(0.1),
                        child: Text(
                          room.roomName.isNotEmpty ? room.roomName[0] : '？',
                          style: const TextStyle(
                              color: Color(0xFF06C755),
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(room.roomName,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('トーク履歴: ${room.dateGroups.length}日分'),
                      trailing: const Icon(Icons.arrow_forward_ios,
                          size: 16, color: Colors.grey),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ChatRoomView(room: room)),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
