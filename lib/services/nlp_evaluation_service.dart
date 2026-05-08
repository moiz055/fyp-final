import 'dart:convert';
import 'package:http/http.dart' as http;

class NlpEvaluationService {
  // PASTE_DEPLOYED_FUNCTION_URL_HERE
  // Replace this url with your deployed Firebase Function URL after running `firebase deploy --only functions`
  static const String evaluateInterviewUrl = "https://evaluateinterview-okcozveadq-uc.a.run.app";

  static Future<bool> evaluateInterview(String sessionId) async {
    print('NLP evaluation started for sessionId $sessionId');
    try {
      final  body = jsonEncode({
        "sessionId": sessionId
      });
      print('NLP function request body: $body');

      final response = await http.post(
        Uri.parse(evaluateInterviewUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: body,
      ).timeout(const Duration(seconds: 40));

      print('NLP function response status: ${response.statusCode}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        print('NLP function response body: ${response.body}');
        return true;
      } else {
        print('NLP function failed with body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error calling evaluateInterview NLP function: $e');
      return false;
    }
  }
}
