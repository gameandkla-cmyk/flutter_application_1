import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/eq_band.dart';
import '../data/levels.dart';
import '../widgets/eq_graph.dart';
import '../widgets/audio_player.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<EqBand> _userBands; // EQ bands ของผู้เล่น
  bool _showAnswer = false;     // แสดงเฉลยหรือยัง

  @override
  void initState() {
    super.initState();
    _initUserBands();
  }

  // สร้าง bands เริ่มต้นของผู้เล่น (เส้นตรงที่ 0 dB)
  void _initUserBands() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final currentLevel = _getCurrentLevel(gameProvider);

    setState(() {
      _userBands = currentLevel.answer.map((band) {
        return EqBand(
          frequency: band.frequency,
          gain: 0,  // เริ่มที่ 0 dB
          q: band.q,
        );
      }).toList();
      _showAnswer = false;
    });
  }

  // ดึง level ปัจจุบัน
  dynamic _getCurrentLevel(GameProvider gameProvider) {
    final soundType = gameProvider.state.selectedSound;
    final levelIndex = gameProvider.state.currentLevel - 1;
    final levels = Levels.getLevels(soundType);
    return levels[levelIndex];
  }

  // กด Confirm ส่งคำตอบ
  void _confirmAnswer() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final currentLevel = _getCurrentLevel(gameProvider);

    // คำนวณคะแนน
    int score = gameProvider.calculateScore(
      currentLevel.answer,
      _userBands,
    );

    // เพิ่มคะแนน
    gameProvider.addScore(score);
    gameProvider.completeLevel();

    // แสดงเฉลย
    setState(() => _showAnswer = true);

    // แสดง Dialog ผลคะแนน
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Text(
          score >= 80 ? '🎉 ยอดเยี่ยม!' : score >= 50 ? '👍 ดีมาก!' : '💪 ลองใหม่อีกครั้ง!',
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'คะแนน: $score / 100',
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'กราฟสีเหลืองคือคำตอบของคุณ\nกราฟสีเขียวคือเฉลย',
              style: TextStyle(color: Colors.white54, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          // ปุ่มไป level ถัดไป
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _goNextLevel(gameProvider);
            },
            child: const Text(
              'Level ถัดไป',
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  // ไป level ถัดไปหรือจบเกม
  void _goNextLevel(GameProvider gameProvider) {
    final levels = Levels.getLevels(gameProvider.state.selectedSound);

    if (gameProvider.state.currentLevel >= levels.length) {
      // จบทุก level แล้ว ไปหน้า result
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ResultScreen()),
      );
    } else {
      // ไป level ถัดไป
      gameProvider.nextLevel();
      _initUserBands();
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final currentLevel = _getCurrentLevel(gameProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Level ${gameProvider.state.currentLevel} — ${currentLevel.title}',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'คะแนน: ${gameProvider.state.score}',
                style: const TextStyle(color: Colors.orange),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // คำอธิบาย level
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                currentLevel.description,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 16),

            // EQ Graph ของผู้เล่น
            Expanded(
              child: EqGraph(
                bands: _userBands,
                onBandsChanged: (newBands) {
                  setState(() => _userBands = newBands);
                },
                interactive: !_showAnswer,
              ),
            ),

            const SizedBox(height: 16),

            // ปุ่มเล่นเสียง
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                AudioPlayerWidget(
                  audioPath: currentLevel.audioQuestion,
                  label: 'ฟังโจทย์',
                  color: Colors.blue,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ปุ่ม Confirm
            if (!_showAnswer)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _confirmAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'ยืนยันคำตอบ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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