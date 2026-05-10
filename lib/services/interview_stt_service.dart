import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class InterviewSttService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isAvailable = false;
  bool _isListening = false;

  bool get isAvailable => _isAvailable;
  bool get isListening => _isListening;

  Future<bool> initialize() async {
    try {
      var status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        print("Microphone permission denied");
        return false;
      }
      
      _isAvailable = await _speechToText.initialize(
        onError: (val) => print("STT Error: $val"),
        onStatus: (val) => print("STT Status: $val"),
      );
      print("STT initialized: $_isAvailable");
      return _isAvailable;
    } catch (e) {
      print("STT Init Error: $e");
      return false;
    }
  }

  Future<void> startListening(Function(String) onResult) async {
    if (!_isAvailable) {
      print("STT is not available to start listening");
      return;
    }
    if (_isListening) {
      print("Already listening");
      return;
    }

    _isListening = true;
    print("Listening started");
    try {
      await _speechToText.listen(
        onResult: (result) {
          if (result.finalResult) {
            print("Speech final result: ${result.recognizedWords}");
          } else {
            print("Speech partial result: ${result.recognizedWords}");
          }
          onResult(result.recognizedWords);
        },
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 60),
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      );
    } catch (e) {
      print("STT listen exception: $e");
      _isListening = false;
    }
  }

  Future<void> stopListening() async {
    if (_isListening || _speechToText.isListening) {
      print("Listening stopped");
      await _speechToText.stop();
      _isListening = false;
    }
  }

  Future<void> cancel() async {
    if (_isListening || _speechToText.isListening) {
      await _speechToText.cancel();
      _isListening = false;
    }
  }

  Future<void> dispose() async {
    await cancel();
  }
}
