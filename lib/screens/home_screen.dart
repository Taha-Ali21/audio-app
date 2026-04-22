import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../audio_service.dart';
import '../widgets/audio_player_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final AudioService audioService = AudioService();

  List<String> tracks = [];
  String? currentTrack;
  bool _isLoading = true;
  String? _error;

  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  // ── Design tokens ────────────────────────────────────────────────────────
  static const _bg = Color(0xFF0A0A0F);
  static const _surface = Color(0xFF13131A);
  static const _card = Color(0xFF1C1C27);
  static const _accent = Color(0xFFE8C86D);
  static const _textSub = Color(0xFF8A8799);
  static const _fav = Color(0xFFE05C5C);

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    _loadTracks();

    audioService.player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (audioService.isRepeating && currentTrack != null) {
          audioService.play(currentTrack!); // ✅ fixed
        } else {
          _playNext();
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    audioService.player.dispose();
    super.dispose();
  }

  Future<void> _loadTracks() async {
    try {
      final fetchedTracks = await audioService.fetchAudioFiles();
      setState(() {
        tracks = fetchedTracks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load tracks: $e';
        _isLoading = false;
      });
    }
  }

  void _playTrack(String track) {
    audioService.play(track); // ✅ fixed - no more URL prefix
    setState(() => currentTrack = track);
    if (!_slideController.isCompleted) _slideController.forward();
  }

  void _playNext() {
    if (tracks.isEmpty || currentTrack == null) return;
    final idx = tracks.indexOf(currentTrack!);
    if (idx + 1 < tracks.length) _playTrack(tracks[idx + 1]);
  }

  void _playPrevious() {
    if (tracks.isEmpty || currentTrack == null) return;
    final idx = tracks.indexOf(currentTrack!);
    if (idx - 1 >= 0) _playTrack(tracks[idx - 1]);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────
  String _cleanName(String track) =>
      track.replaceAll('.mp3', '').replaceAll('_', ' ');

  String _trackIndex(String track) {
    final idx = tracks.indexOf(track);
    return idx >= 0 ? '${(idx + 1).toString().padLeft(2, '0')}' : '--';
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
            if (currentTrack != null) _buildPlayerBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      decoration: const BoxDecoration(
        color: _surface,
        border: Border(
          bottom: BorderSide(color: Color(0xFF252530), width: 1),
        ),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SONIQUE',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                  letterSpacing: 5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${tracks.length} tracks',
                style: const TextStyle(
                  fontSize: 11,
                  color: _textSub,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          _HeaderChip(
            icon: Icons.shuffle_rounded,
            active: audioService.isShuffling,
            onTap: () => setState(() => audioService.toggleShuffle()),
          ),
          const SizedBox(width: 10),
          _HeaderChip(
            icon: Icons.repeat_rounded,
            active: audioService.isRepeating,
            onTap: () => setState(() => audioService.toggleRepeat()),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildLoader();
    if (_error != null) return _buildError();
    if (tracks.isEmpty) return _buildEmpty();
    return _buildTrackList();
  }

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(_accent),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Loading library…',
            style: TextStyle(color: _textSub, fontSize: 13, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _fav.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded, color: _fav, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: _textSub, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _loadTracks();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: Color(0xFF0A0A0F),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Text(
        'No tracks found.',
        style: TextStyle(color: _textSub, fontSize: 14, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildTrackList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];
        final isPlaying = track == currentTrack;
        final isFav = audioService.isFavorite(track);

        return _TrackTile(
          index: _trackIndex(track),
          name: _cleanName(track),
          isPlaying: isPlaying,
          isFav: isFav,
          pulseAnimation: _pulseAnimation,
          onTap: () => _playTrack(track),
          onFavTap: () => setState(() => audioService.toggleFavorite(track)),
        );
      },
    );
  }

  Widget _buildPlayerBar() {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        decoration: const BoxDecoration(
          color: _card,
          border: Border(top: BorderSide(color: Color(0xFF252530), width: 1)),
        ),
        child: AudioPlayerWidget(
          audioService: audioService,
          trackName: currentTrack!,
          onNext: _playNext,
          onPrevious: _playPrevious,
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  static const _accent = Color(0xFFE8C86D);
  static const _surface = Color(0xFF252530);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active ? _accent.withOpacity(0.15) : _surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? _accent : Colors.transparent,
            width: 1,
          ),
        ),
        child: Icon(icon,
            size: 18, color: active ? _accent : const Color(0xFF8A8799)),
      ),
    );
  }
}

class _TrackTile extends StatefulWidget {
  const _TrackTile({
    required this.index,
    required this.name,
    required this.isPlaying,
    required this.isFav,
    required this.pulseAnimation,
    required this.onTap,
    required this.onFavTap,
  });

  final String index;
  final String name;
  final bool isPlaying;
  final bool isFav;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;
  final VoidCallback onFavTap;

  @override
  State<_TrackTile> createState() => _TrackTileState();
}

class _TrackTileState extends State<_TrackTile> {
  bool _pressed = false;

  static const _card = Color(0xFF1C1C27);
  static const _accent = Color(0xFFE8C86D);
  static const _textPri = Color(0xFFF0EDE6);
  static const _textSub = Color(0xFF8A8799);
  static const _fav = Color(0xFFE05C5C);

  @override
  Widget build(BuildContext context) {
    final isPlaying = widget.isPlaying;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isPlaying
              ? _accent.withOpacity(0.08)
              : _pressed
                  ? _card.withOpacity(0.7)
                  : _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPlaying ? _accent.withOpacity(0.35) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: isPlaying
                  ? ScaleTransition(
                      scale: widget.pulseAnimation,
                      child: const Icon(Icons.graphic_eq_rounded,
                          color: Color(0xFFE8C86D), size: 20),
                    )
                  : Text(
                      widget.index,
                      style: const TextStyle(
                        color: _textSub,
                        fontSize: 12,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                widget.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isPlaying ? _accent : _textPri,
                  fontWeight: isPlaying ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 14,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            GestureDetector(
              onTap: widget.onFavTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    widget.isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(widget.isFav),
                    color: widget.isFav ? _fav : _textSub,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
