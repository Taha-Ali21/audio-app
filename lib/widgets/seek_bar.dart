import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class SeekBar extends StatefulWidget {
  final AudioPlayer player;
  const SeekBar({required this.player, super.key});

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double _position = 0.0;
  bool _dragging = false;
  double _dragValue = 0.0;

  static const _accent = Color(0xFFE8C86D);

  @override
  void initState() {
    super.initState();
    widget.player.positionStream.listen((pos) {
      if (!_dragging) {
        final duration = widget.player.duration ?? Duration.zero;
        setState(() {
          _position = duration.inMilliseconds == 0
              ? 0
              : pos.inMilliseconds / duration.inMilliseconds;
        });
      }
    });
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.player.duration ?? Duration.zero;
    final currentMs =
        (_dragging ? _dragValue : _position) * duration.inMilliseconds;
    final current = Duration(milliseconds: currentMs.toInt());

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: _accent,
            inactiveTrackColor: const Color(0xFF252530),
            thumbColor: _accent,
            overlayColor: _accent.withOpacity(0.2),
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          ),
          child: Slider(
            value: _dragging ? _dragValue : _position,
            onChangeStart: (v) => setState(() {
              _dragging = true;
              _dragValue = v;
            }),
            onChanged: (v) => setState(() => _dragValue = v),
            onChangeEnd: (v) {
              final seekPos = duration * v;
              widget.player.seek(seekPos);
              setState(() => _dragging = false);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_format(current),
                  style:
                      const TextStyle(color: Color(0xFF8A8799), fontSize: 11)),
              Text(_format(duration),
                  style:
                      const TextStyle(color: Color(0xFF8A8799), fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }
}
