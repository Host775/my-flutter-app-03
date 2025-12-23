
import 'dart:async';
import 'dart:io';
import 'dart:developer' as developer;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

// Data model for a meditation track
class MeditationTrack {
  final String title;
  final String url;

  const MeditationTrack({required this.title, required this.url});
}

// Playlist of meditation tracks from GitHub
final List<MeditationTrack> meditationTracks = List.generate(
  9,
  (index) => MeditationTrack(
    title: 'Relaxing Track ${index + 1}',
    url: 'https://github.com/Host775/my-flutter-app-03/releases/tag/v1.0',
  ),
);

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int? _currentlyPlayingIndex;

  // Player state
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Download state
  final Map<int, bool> _isDownloading = {};
  final Map<int, String> _localFilePaths = {};

  // Stream subscriptions
  late StreamSubscription<PlayerState> _playerStateSubscription;
  late StreamSubscription<Duration> _durationSubscription;
  late StreamSubscription<Duration> _positionSubscription;

  @override
  void initState() {
    super.initState();
    _checkFiles();

    _playerStateSubscription = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _durationSubscription = _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
      }
    });

    _positionSubscription = _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });
  }

  @override
  void dispose() {
    _playerStateSubscription.cancel();
    _durationSubscription.cancel();
    _positionSubscription.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _checkFiles() async {
    final appDir = await getApplicationDocumentsDirectory();
    for (int i = 0; i < meditationTracks.length; i++) {
      final track = meditationTracks[i];
      final fileName = track.url.split('/').last;
      final file = File('${appDir.path}/$fileName');
      if (await file.exists()) {
        setState(() {
          _localFilePaths[i] = file.path;
        });
      }
    }
  }

  Future<void> _downloadAudio(int index) async {
    if (_isDownloading[index] == true) return;

    setState(() {
      _isDownloading[index] = true;
    });

    try {
      final track = meditationTracks[index];
      final response = await http.get(Uri.parse(track.url));

      if (response.statusCode == 200) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = track.url.split('/').last;
        final file = File('${appDir.path}/$fileName');
        await file.writeAsBytes(response.bodyBytes);

        setState(() {
          _localFilePaths[index] = file.path;
          _isDownloading[index] = false;
        });
        _playAudio(index); // Auto-play after download
      } else {
        throw Exception('Failed to download file');
      }
    } catch (e, s) {
      developer.log('Error downloading audio', name: 'meditation_audio', error: e, stackTrace: s);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error downloading audio. Please try again.')),
        );
      }
      setState(() {
        _isDownloading[index] = false;
      });
    }
  }

  void _playAudio(int index) async {
    final localPath = _localFilePaths[index];
    if (localPath == null) {
      // Should not happen if UI is correct, but as a fallback
      _downloadAudio(index);
      return;
    }

    if (_currentlyPlayingIndex == index) {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.resume();
      }
      return;
    }

    if (_isPlaying || _currentlyPlayingIndex != null) {
      await _audioPlayer.stop();
       setState(() {
         _position = Duration.zero;
        _duration = Duration.zero;
      });
    }

    try {
      await _audioPlayer.play(DeviceFileSource(localPath));
      setState(() {
        _currentlyPlayingIndex = index;
      });
    } catch (e, s) {
      developer.log('Error playing audio file', name: 'meditation_audio', error: e, stackTrace: s);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error playing audio file.')),
      );
      setState(() {
        _currentlyPlayingIndex = null;
      });
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Meditation', style: GoogleFonts.oswald()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        itemCount: meditationTracks.length,
        itemBuilder: (context, index) {
          final track = meditationTracks[index];
          final isCurrentlyPlaying = _currentlyPlayingIndex == index;
          final isDownloaded = _localFilePaths.containsKey(index);
          final isDownloading = _isDownloading[index] == true;

          return Card(
            elevation: 4.0,
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          track.title,
                          style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isDownloading)
                        const SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(),
                        )
                      else if (isDownloaded)
                        IconButton(
                          icon: Icon(
                             isCurrentlyPlaying && _isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                            size: 30,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          onPressed: () => _playAudio(index),
                        )
                      else
                        IconButton(
                          icon: const Icon(
                            Icons.download_for_offline_outlined,
                            size: 30,
                          ),
                          onPressed: () => _downloadAudio(index),
                        ),
                    ],
                  ),
                  if (isCurrentlyPlaying)
                    _PlayerControls(
                      audioPlayer: _audioPlayer,
                      duration: _duration,
                      position: _position,
                      formatDuration: _formatDuration,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


class _PlayerControls extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final Duration duration;
  final Duration position;
  final String Function(Duration) formatDuration;

  const _PlayerControls({
    required this.audioPlayer,
    required this.duration,
    required this.position,
    required this.formatDuration,
  });

 @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
            ),
            child: Slider(
              min: 0.0,
              max: duration.inMilliseconds.toDouble(),
              value: position.inMilliseconds.toDouble().clamp(0.0, duration.inMilliseconds.toDouble()),
              onChanged: (value) async {
                final newPosition = Duration(milliseconds: value.round());
                await audioPlayer.seek(newPosition);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(position),
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                formatDuration(duration),
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
