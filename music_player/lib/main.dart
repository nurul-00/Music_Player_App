import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MusicPlayerApp());
}

class MusicPlayerApp extends StatelessWidget {
  const MusicPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Spotify-like dark + green theme
    final Color bg = const Color(0xFF121212);
    final Color accent = const Color(0xFF1DB954);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Music Player',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(fontSize: 14),
        ),
      ),
      home: const MusicHomePage(),
    );
  }
}

class Song {
  final String title;
  final String artist;
  final String url;
  final String imageUrl;

  const Song({
    required this.title,
    required this.artist,
    required this.url,
    required this.imageUrl,
  });
}

class MusicHomePage extends StatefulWidget {
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
}

class _MusicHomePageState extends State<MusicHomePage> with SingleTickerProviderStateMixin {
  // Playlist (3+ songs). Use reliable sample mp3 urls and nice images.
  final List<Song> songs = const [
    Song(
      title: 'Epic Voyage',
      artist: 'ChillHop',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      imageUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=800&q=80',
    ),
    Song(
      title: 'Midnight Jazz',
      artist: 'Smooth Beats',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      imageUrl: 'https://images.unsplash.com/photo-1505577058444-a3dabf7a1a7c?w=800&q=80',
    ),
    Song(
      title: 'Gentle Piano',
      artist: 'Calm Studio',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      imageUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=800&q=80',
    ),
  ];

  late final AudioPlayer _player;
  int _currentIndex = 0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  PlayerState _playerState = PlayerState.stopped;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  // animation for album art pop
  late final AnimationController _artController;
  late final Animation<double> _artAnim;

  @override
  void initState() {
    super.initState();

    _player = AudioPlayer();
    _artController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _artAnim = CurvedAnimation(parent: _artController, curve: Curves.easeOutBack);

    _posSub = _player.onPositionChanged.listen((p) {
      setState(() => _position = p);
    });

    _durSub = _player.onDurationChanged.listen((d) {
      setState(() => _duration = d);
    });

    _stateSub = _player.onPlayerStateChanged.listen((s) {
      setState(() {
        _playerState = s;
        // pop animation when playing
        if (_playerState == PlayerState.playing) {
          _artController.forward();
        } else {
          _artController.reverse();
        }
      });
    });

    // try preload first song
    _setSong(_currentIndex, autoPlay: false);
  }

  Future<void> _setSong(int index, {bool autoPlay = true}) async {
    final newIndex = (index % songs.length + songs.length) % songs.length;
    _currentIndex = newIndex;
    final track = songs[_currentIndex];

    try {
      await _player.stop();
      // audioplayers 1.1.1 supports setSourceUrl or setUrl in different versions.
      // We use setSourceUrl if available, otherwise setUrl fallback:
      try {
        await _player.setSourceUrl(track.url);
      } catch (_) {
        // fallback
        try {
          await _player.setUrl(track.url);
        } catch (e) {
          // ignore network error: UI will still show song info
        }
      }
    } catch (_) {
      // ignore
    }

    // reset position/duration if no duration yet; duration stream will update later
    setState(() {
      _position = Duration.zero;
      // keep duration as is until audio provides it; otherwise approximate with 0
      // (some servers don't send duration)
    });

    if (autoPlay) {
      await _player.resume();
    }
  }

  Future<void> _playPause() async {
    if (_playerState == PlayerState.playing) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  Future<void> _next() async {
    final nextIdx = (_currentIndex + 1) % songs.length;
    await _setSong(nextIdx, autoPlay: true);
  }

  Future<void> _previous() async {
    final prevIdx = (_currentIndex - 1 + songs.length) % songs.length;
    await _setSong(prevIdx, autoPlay: true);
  }

  String _time(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds.remainder(60)).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    _artController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF1DB954);
    final bgGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF050505), Color(0xFF121212)],
    );

    final current = songs[_currentIndex];

    // slider safe bounds
    final maxMs = _duration.inMilliseconds > 0 ? _duration.inMilliseconds.toDouble() : 1.0;
    final posMs = _position.inMilliseconds.clamp(0, _duration.inMilliseconds).toDouble();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('Music Player', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
            tooltip: 'Search',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: Column(
          children: [
            const SizedBox(height: 8),

            // Now playing card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () {
                  // open detail with hero
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerDetail(song: current, isPlaying: _playerState == PlayerState.playing, onPrev: _previous, onNext: _next, onPlayPause: _playPause)));
                },
                child: Hero(
                  tag: 'card_${current.title}',
                  child: Card(
                    color: Colors.black54,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // album art with animation
                          ScaleTransition(
                            scale: _artAnim.drive(Tween(begin: 0.98, end: 1.02)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                current.imageUrl,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                loadingBuilder: (c, child, prog) {
                                  if (prog == null) return child;
                                  return Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey[900],
                                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                  );
                                },
                                errorBuilder: (c, e, s) {
                                  return Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey[900],
                                    child: const Icon(Icons.music_note, size: 48, color: Colors.white24),
                                  );
                                },
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(current.title, style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 6),
                                Text(current.artist, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                                const SizedBox(height: 12),

                                // progress slider and time
                                Column(
                                  children: [
                                    SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                                        trackHeight: 3,
                                        activeTrackColor: accent,
                                        inactiveTrackColor: Colors.white12,
                                        thumbColor: accent,
                                      ),
                                      child: Slider(
                                        min: 0,
                                        max: maxMs,
                                        value: posMs,
                                        onChanged: (v) async {
                                          final seekTo = Duration(milliseconds: v.toInt());
                                          await _player.seek(seekTo);
                                        },
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(_time(_position), style: const TextStyle(fontSize: 12)),
                                        Text(_duration == Duration.zero ? '00:00' : _time(_duration), style: const TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // controls
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    IconButton(
                                      onPressed: _previous,
                                      icon: const Icon(Icons.skip_previous_rounded),
                                      iconSize: 30,
                                    ),
                                    const SizedBox(width: 8),

                                    // central play button - rounded
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accent,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      ),
                                      onPressed: _playPause,
                                      child: Icon(_playerState == PlayerState.playing ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 28),
                                    ),

                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: _next,
                                      icon: const Icon(Icons.skip_next_rounded),
                                      iconSize: 30,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Playlist header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6),
              child: Row(
                children: const [
                  Text('Playlist', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            // Playlist list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: songs.length,
                itemBuilder: (context, i) {
                  final s = songs[i];
                  final selected = i == _currentIndex;
                  return GestureDetector(
                    onTap: () => _setSong(i, autoPlay: true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white10 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: selected ? Border.all(color: accent.withOpacity(0.6)) : null,
                      ),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            s.imageUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: Colors.grey[900], width: 56, height: 56, child: const Icon(Icons.music_note)),
                          ),
                        ),
                        title: Text(s.title),
                        subtitle: Text(s.artist, style: const TextStyle(color: Colors.white70)),
                        trailing: IconButton(
                          icon: Icon(selected && _playerState == PlayerState.playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: accent, size: 30),
                          onPressed: () => _setSong(i, autoPlay: true),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class PlayerDetail extends StatelessWidget {
  final Song song;
  final bool isPlaying;
  final Future<void> Function() onPrev;
  final Future<void> Function() onNext;
  final Future<void> Function() onPlayPause;

  const PlayerDetail({
    super.key,
    required this.song,
    required this.isPlaying,
    required this.onPrev,
    required this.onNext,
    required this.onPlayPause,
  });

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF1DB954);
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      backgroundColor: Colors.transparent,
      body: Center(
        child: Hero(
          tag: 'card_${song.title}',
          child: Card(
            color: Colors.black54,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(song.imageUrl, width: 220, height: 220, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 14),
                  Text(song.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(song.artist, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: () => onPrev(), icon: const Icon(Icons.skip_previous), iconSize: 36),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => onPlayPause(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(16),
                        ),
                        child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 30),
                      ),
                      const SizedBox(width: 10),
                      IconButton(onPressed: () => onNext(), icon: const Icon(Icons.skip_next), iconSize: 36),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
