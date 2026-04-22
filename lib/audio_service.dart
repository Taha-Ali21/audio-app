import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:math';

class AudioService {
  AudioService._internal();
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;

  final AudioPlayer player = AudioPlayer();

  // ── State ─────────────────────────────
  bool isShuffling = false;
  bool isRepeating = false;

  String? currentTrack;

  final List<String> favoriteTracks = [];
  final List<String> queue = [];

  static const String _bucketBaseUrl =
      'https://ujclcuxrvlsppkrrybmw.supabase.co/storage/v1/object/public/audio_bucket';

  // ── FETCH FILES ───────────────────────
  Future<List<String>> fetchAudioFiles() async {
    try {
      final response =
          await Supabase.instance.client.storage.from('audio_bucket').list();

      final tracks = response
          .map((file) => file.name)
          .where((name) => name.endsWith('.mp3'))
          .toList();

      return tracks;
    } catch (e) {
      print('❌ Fetch error: $e');
      return [];
    }
  }

  // ── SEARCH ────────────────────────────
  /// Filters a list of tracks based on a search query
  List<String> searchTracks(List<String> allTracks, String query) {
    if (query.isEmpty) return allTracks;
    return allTracks
        .where((track) => track.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // ── PLAY ──────────────────────────────
  Future<void> play(String track) async {
    try {
      currentTrack = track;

      final url = '$_bucketBaseUrl/$track';

      await player.setUrl(url);
      await player.play();
    } catch (e) {
      print('❌ Play error: $e');
    }
  }

  void pause() => player.pause();
  void stop() => player.stop();

  // ── NEXT / PREV ───────────────────────
  void playNext(List<String> tracks) {
    if (tracks.isEmpty || currentTrack == null) return;

    String nextTrack;

    if (queue.isNotEmpty) {
      nextTrack = queue.removeAt(0);
    } else if (isShuffling) {
      nextTrack = _getRandomTrack(tracks);
    } else {
      final idx = tracks.indexOf(currentTrack!);

      if (idx + 1 < tracks.length) {
        nextTrack = tracks[idx + 1];
      } else if (isRepeating) {
        nextTrack = tracks.first;
      } else {
        stop();
        return;
      }
    }

    play(nextTrack);
  }

  void playPrevious(List<String> tracks) {
    if (tracks.isEmpty || currentTrack == null) return;

    final idx = tracks.indexOf(currentTrack!);
    if (idx > 0) {
      play(tracks[idx - 1]);
    }
  }

  String _getRandomTrack(List<String> tracks) {
    final random = Random();
    String track;

    do {
      track = tracks[random.nextInt(tracks.length)];
    } while (track == currentTrack && tracks.length > 1);

    return track;
  }

  // ── FAVORITES ─────────────────────────
  void toggleFavorite(String track) {
    if (favoriteTracks.contains(track)) {
      favoriteTracks.remove(track);
    } else {
      favoriteTracks.add(track);
    }
  }

  void clearFavorites() {
    favoriteTracks.clear();
    print('✅ Favorites cleared');
  }

  bool isFavorite(String track) => favoriteTracks.contains(track);

  List<String> getFavorites() => favoriteTracks;

  // ── QUEUE SYSTEM ──────────────────────
  void addToQueue(String track) {
    queue.add(track);
  }

  void clearQueue() {
    queue.clear();
  }

  List<String> getQueue() => queue;

  // ── SETTINGS ──────────────────────────
  void toggleShuffle() => isShuffling = !isShuffling;
  void toggleRepeat() => isRepeating = !isRepeating;

  // ── CLEANUP ───────────────────────────
  void dispose() {
    player.dispose();
  }
}
