
import 'dart:async';
import 'dart:developer' as developer;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/chapter_data.dart'; // To get chapter titles

class AudiobookScreen extends StatefulWidget {
  const AudiobookScreen({super.key});

  @override
  State<AudiobookScreen> createState() => _AudiobookScreenState();
}

class _AudiobookScreenState extends State<AudiobookScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int? _currentlyPlayingIndex;

  // Player state
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Stream subscriptions
  late StreamSubscription<PlayerState> _playerStateSubscription;
  late StreamSubscription<Duration> _durationSubscription;
  late StreamSubscription<Duration> _positionSubscription;

  // Using a secure (https) and reliable dummy URL for demonstration
  final String _dummyAudioUrl =
      'https://s3.amazonaws.com/scifri-episodes/scifri20181123-episode.mp3';

  @override
  void initState() {
    super.initState();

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

  void _playAudio(int index) async {
    if (_currentlyPlayingIndex == index) {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.resume();
      }
      return;
    }

    // Stop any currently playing audio
    if (_isPlaying || _currentlyPlayingIndex != null) {
      await _audioPlayer.stop();
      setState(() {
        _position = Duration.zero;
        _duration = Duration.zero;
      });
    }

    try {
      await _audioPlayer.play(UrlSource(_dummyAudioUrl));
      setState(() {
        _currentlyPlayingIndex = index;
      });
    } catch (e, s) {
      developer.log('Error loading audio source', name: 'audiobook', error: e, stackTrace: s);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error loading audio: Please try again.')),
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
        title: Text('Audiobook Chapters', style: GoogleFonts.oswald()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        itemCount: allChapters.length,
        itemBuilder: (context, index) {
          final chapter = allChapters[index];
          final isCurrentlyPlaying = _currentlyPlayingIndex == index;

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
                          chapter.title,
                          style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          isCurrentlyPlaying && _isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          size: 30,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: () => _playAudio(index),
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
