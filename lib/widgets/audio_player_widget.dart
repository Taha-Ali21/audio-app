import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../audio_service.dart';
import 'seek_bar.dart';

class AudioPlayerWidget extends StatefulWidget {
  final AudioService audioService;
  final String trackName;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const AudioPlayerWidget({
    super.key,
    required this.audioService,
    required this.trackName,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  @override
  Widget build(BuildContext context) {
    final audio = widget.audioService;

    return Container(
      color: Colors.grey[900],
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Track name
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              widget.trackName.replaceAll('.mp3', '').replaceAll('_', ' '),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Seek bar
          SeekBar(player: audio.player),

          // Controls row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Shuffle
              IconButton(
                icon: Icon(
                  Icons.shuffle,
                  color: audio.isShuffling ? Colors.blue : Colors.white54,
                ),
                onPressed: () => setState(() => audio.toggleShuffle()),
              ),

              // Previous
              IconButton(
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                onPressed: widget.onPrevious,
              ),

              // ✅ Single play/pause toggle button using StreamBuilder
              StreamBuilder<PlayerState>(
                stream: audio.player.playerStateStream,
                builder: (context, snapshot) {
                  final playerState = snapshot.data;
                  final isPlaying = playerState?.playing ?? false;
                  final processingState = playerState?.processingState;

                  // Show loading spinner while buffering
                  if (processingState == ProcessingState.loading ||
                      processingState == ProcessingState.buffering) {
                    return const SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    );
                  }

                  return IconButton(
                    iconSize: 40,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      if (isPlaying) {
                        audio.pause(); // ✅ pause
                      } else {
                        audio.player.play(); // ✅ resume (not restart)
                      }
                    },
                  );
                },
              ),

              // Next
              IconButton(
                icon: const Icon(Icons.skip_next, color: Colors.white),
                onPressed: widget.onNext,
              ),

              // Repeat
              IconButton(
                icon: Icon(
                  Icons.repeat,
                  color: audio.isRepeating ? Colors.blue : Colors.white54,
                ),
                onPressed: () => setState(() => audio.toggleRepeat()),
              ),

              // Favorite
              IconButton(
                icon: Icon(
                  audio.isFavorite(widget.trackName)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: Colors.redAccent,
                ),
                onPressed: () =>
                    setState(() => audio.toggleFavorite(widget.trackName)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
