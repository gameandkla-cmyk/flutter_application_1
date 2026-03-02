import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/eq_band.dart';

class GameProvider extends ChangeNotifier {
  GameState _state = GameState();

  // ดึงข้อมูล state ปัจจุบัน
  GameState get state => _state;

  // เปลี่ยนประเภทเสียง
  void selectSound(SoundType type) {
    _state = _state.copyWith(
      selectedSound: type,
      currentLevel: 1,
      score: 0,
    );
    notifyListeners();
  }

  // เพิ่มคะแนน
  void addScore(int points) {
    _state = _state.copyWith(
      score: _state.score + points,
    );
    notifyListeners();
  }

  // ไป level ถัดไป
  void nextLevel() {
    _state = _state.copyWith(
      currentLevel: _state.currentLevel + 1,
      isCompleted: false,
    );
    notifyListeners();
  }

  // จบ level นี้
  void completeLevel() {
    _state = _state.copyWith(isCompleted: true);
    notifyListeners();
  }

  // รีเซ็ตเกมใหม่
  void resetGame() {
    _state = GameState();
    notifyListeners();
  }

  // คำนวณคะแนนจากความใกล้เคียงของคำตอบ
  int calculateScore(List<EqBand> answer, List<EqBand> userAnswer) {
    if (answer.length != userAnswer.length) return 0;

    double totalError = 0;

    for (int i = 0; i < answer.length; i++) {
      // คำนวณความต่างของ frequency และ gain
      double freqError = (answer[i].frequency - userAnswer[i].frequency).abs();
      double gainError = (answer[i].gain - userAnswer[i].gain).abs();

      totalError += freqError / 1000 + gainError;
    }

    // แปลงเป็นคะแนน 0-100
    int score = (100 - totalError * 10).clamp(0, 100).toInt();
    return score;
  }
}