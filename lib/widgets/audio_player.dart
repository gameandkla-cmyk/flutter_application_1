import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String audioPath;   // path ของไฟล์เสียง
  final String label;       // ชื่อปุ่ม เช่น "Question" หรือ "Preview"
  final Color color;        // สีปุ่ม

  const AudioPlayerWidget({
    Key? key,
    required this.audioPath,
    required this.label,
    this.color = Colors.orange,
  }) : super(key: key);

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _player;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _setupPlayer();
  }

  // โหลดไฟล์เสียง
  Future<void> _setupPlayer() async {
    try {
      await _player.setAsset(widget.audioPath);
    } catch (e) {
      debugPrint('Error loading audio: $e');
    }
  }

  // กดเล่น/หยุด
  Future<void> _togglePlay() async {
    try {
      if (_isPlaying) {
        await _player.stop();
        setState(() => _isPlaying = false);
      } else {
        await _player.seek(Duration.zero); // เล่นจากต้น
        await _player.play();
        setState(() => _isPlaying = true);

        // เมื่อเล่นจบให้ reset
        _player.playerStateStream.listen((state) {
          if (state.processingState == ProcessingState.completed) {
            setState(() => _isPlaying = false);
          }
        });
      }
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _togglePlay,
      icon: Icon(
        _isPlaying ? Icons.stop : Icons.play_arrow,
        color: Colors.white,
      ),
      label: Text(
        _isPlaying ? 'หยุด' : widget.label,
        style: const TextStyle(color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: _isPlaying
            ? Colors.red.withOpacity(0.8)
            : widget.color.withOpacity(0.8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}