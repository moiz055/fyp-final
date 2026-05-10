import 'package:flutter_tts/flutter_tts.dart';
import 'dart:async';

class QuestionTtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  bool get isSpeaking => _isSpeaking;

  Future<void> initialize() async {
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      print("TTS initialized");
    } catch (e) {
      print("TTS Init Error: $e");
    }
  }

  Future<void> speakQuestion(String text) async {
    if (_isSpeaking) {
      await stop();
    }
    _isSpeaking = true;
    print("Speaking question: $text");
    
    Completer<void> completer = Completer<void>();
    
    _flutterTts.setCompletionHandler(() {
      print("Question speech completed via handler");
      if (!completer.isCompleted) {
        _isSpeaking = false;
        completer.complete();
      }
    });

    _flutterTts.setErrorHandler((msg) {
      print("TTS Error: $msg");
      if (!completer.isCompleted) {
        _isSpeaking = false;
        completer.complete(); // Proceed anyway on error to not block UI
      }
    });

    // Timeout fallback based on text length
    final int timeoutSeconds = (text.length / 10).ceil() + 5;
    
    Timer(Duration(seconds: timeoutSeconds), () {
      if (!completer.isCompleted) {
        print("Question speech completed via timeout");
        _isSpeaking = false;
        completer.complete();
      }
    });

    try {
      var result = await _flutterTts.speak(text);
      if (result == 0 && !completer.isCompleted) {
        // 0 usually means failed to start in some TTS engines
        print("TTS failed to start speaking immediately.");
        _isSpeaking = false;
        completer.complete();
      }
    } catch (e) {
      print("TTS Speak exception: $e");
      if (!completer.isCompleted) {
         _isSpeaking = false;
         completer.complete();
      }
    }

    return completer.future;
  }

  Future<void> stop() async {
    await _flutterTts.stop();
    _isSpeaking = false;
  }

  Future<void> dispose() async {
    await stop();
  }
}
