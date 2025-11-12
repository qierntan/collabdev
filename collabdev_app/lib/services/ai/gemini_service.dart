import 'package:http/http.dart' as http;
import 'dart:convert';

class MessageApiService {
  // API constants
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
  static const int _maxTokens = 2048;
  static const String _apiKey = "AIzaSyC3WZuUgguLSBKVsrzAI53ZsUXhlaYx-t0";

  MessageApiService();

  Future<String> sendMessage(String content) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: _getHeaders(),
        body: _getRequestBody(content),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  // create required headers for gemini API
  Map<String, String> _getHeaders() => {'Content-Type': 'application/json'};

  // format request body according to Gemini API spec
  String _getRequestBody(String content) => jsonEncode({
    'contents': [
      {
        'parts': [
          {'text': content},
        ],
      },
    ],
    'generationConfig': {'temperature': 0.7, 'maxOutputTokens': _maxTokens},
  });

  Future<String> translateMessage(String message, String currentLocale) async {
    try {
      // Ask Gemini AI if the message is already in the target language
      final isMessageInTargetLanguage = await sendMessage(
        'Is this message already in $currentLocale language? Reply with only "yes" or "no": $message',
      );

      // If the message is already in the target language, return it as-is
      if (isMessageInTargetLanguage.trim().toLowerCase() == 'yes') {
        return message;
      }

      // Translation instructions for different locales
      final translationInstructions = {
        'ja':
            'Convert to katakana only (no explanations): Example input: "happy" → output: "ハッピー"',
        'ko':
            'Convert to hangul only (no explanations): Example input: "happy" → output: "해피"',
        'zh':
            'Convert to Chinese characters only (no explanations): Example input: "happy" → output: "开心"',
        'th':
            'Convert to Thai phonetic only (no explanations): Example input: "happy" → output: "แฮปปี้"',
        'ms':
            'Convert to romanized Malay only (no explanations): Example input: "happy" → output: "gembira"',
      };

      final instruction =
          translationInstructions[currentLocale] ??
          'Keep text in English (no explanations)';

      // Translate the message
      final translatedText = await sendMessage('$instruction Input: $message');
      return translatedText;
    } catch (e) {
      print('Error translating message: $e');
      rethrow;
    }
  }
}
