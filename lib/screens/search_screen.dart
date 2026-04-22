import 'package:flutter/material.dart';
import '../audio_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = "";
  List<String> _allTracks = [];

  static const _bg = Color(0xFF0A0A0F);
  static const _card = Color(0xFF1C1C27);
  static const _textSub = Color(0xFF8A8799);

  @override
  void initState() {
    super.initState();
    AudioService().fetchAudioFiles().then((tracks) {
      setState(() => _allTracks = tracks);
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = AudioService();
    final results = service.searchTracks(_allTracks, query);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        title: const Text("Search"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search songs...",
                hintStyle: const TextStyle(color: _textSub),
                filled: true,
                fillColor: _card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Text(
                      "No results",
                      style: TextStyle(color: _textSub),
                    ),
                  )
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final track = results[index];

                      return ListTile(
                        title: Text(
                          track,
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          service.play(track);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
