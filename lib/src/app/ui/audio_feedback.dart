import 'package:flutter/services.dart';

class AudioFeedback {
  AudioFeedback._();

  static Future<void> playStart() async {
    await SystemSound.play(SystemSoundType.click);
  }

  static Future<void> playCorrect() async {
    await SystemSound.play(SystemSoundType.click);
  }

  static Future<void> playTaboo() async {
    await SystemSound.play(SystemSoundType.click);
  }

  static Future<void> playPass() async {
    await SystemSound.play(SystemSoundType.click);
  }

  static Future<void> playTick() async {
    await SystemSound.play(SystemSoundType.click);
  }

  static Future<void> playEnd() async {
    await SystemSound.play(SystemSoundType.click);
  }
}
