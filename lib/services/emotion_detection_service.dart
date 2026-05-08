import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/emotion_prediction.dart';

class EmotionDetectionService {
  // SET THE FASTAPI LOCAL LAPTOP IP HERE FOR TESTING ON PHYSICAL DEVICE
  // E.g., http://192.168.1.15:8000
  // (Both phone and laptop must be on the SAME WiFi network)
  static const String baseUrl = 'http://192.168.18.39:8000';// Replace with actual laptop IP

  Future<bool> checkHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'healthy';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<EmotionPrediction> processFrame({
    required File frameFile,
    required String sessionId,
    required int frameIndex,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/predict'))
        ..fields['session_id'] = sessionId
        ..fields['frame_index'] = frameIndex.toString();

      request.files.add(
        await http.MultipartFile.fromPath('file', frameFile.path),
      );

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 5),
          );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EmotionPrediction.fromJson(data, frameIndex);
      } else {
        final errorMsg = 'Server returned ${response.statusCode}: ${response.body}';
        return EmotionPrediction.error(frameIndex, errorMsg);
      }
    } catch (e) {
      return EmotionPrediction.error(frameIndex, 'Request failed: $e');
    }
  }
}