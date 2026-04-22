import 'package:flutter/material.dart';
import '../audio_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _bg = Color(0xFF0A0A0F);
  static const _card = Color(0xFF1C1C27);
  static const _accent = Color(0xFFE8C86D);

  @override
  Widget build(BuildContext context) {
    final service = AudioService();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        title: const Text("Settings"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(
            icon: Icons.shuffle,
            title: "Shuffle",
            onTap: service.toggleShuffle,
          ),
          _tile(
            icon: Icons.repeat,
            title: "Repeat",
            onTap: service.toggleRepeat,
          ),
          _tile(
            icon: Icons.delete,
            title: "Clear Favorites",
            onTap: service.clearFavorites,
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(icon, color: _accent),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        onTap: onTap,
      ),
    );
  }
}
