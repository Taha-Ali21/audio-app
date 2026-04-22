import 'package:flutter/material.dart';
import '../audio_service.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  static const _bg = Color(0xFF0A0A0F);
  static const _card = Color(0xFF1C1C27);
  static const _accent = Color(0xFFE8C86D);
  static const _textSub = Color(0xFF8A8799);

  @override
  Widget build(BuildContext context) {
    final audioService = AudioService();
    final favorites = audioService.getFavorites();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        title: const Text("Favorites"),
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                "No favorites yet",
                style: TextStyle(color: _textSub),
              ),
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final track = favorites[index];

                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, color: _accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          track,
                          style: const TextStyle(color: Colors.white),
                          overflow: TextOverflow.ellipsis,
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
