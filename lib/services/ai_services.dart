import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class OpenRouterService {
  final String? _apiKey = dotenv.env['OPENAI_API_KEY']; // org-...

  Future<String> askOpenRouter(String prompt) async {
    const String endpoint = 'https://openrouter.ai/api/v1/chat/completions';

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
      'HTTP-Referer': '', 
      'X-Title': 'My Flutter App',
    };

    final body = jsonEncode({
      "model": "openai/gpt-oss-120b", // or any other free model
      "messages": [
        {"role": "user", "content": prompt}
      ],
      "temperature": 0.7,
    });

    final response = await http.post(
      Uri.parse(endpoint),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'].toString().trim();
    } else {
      print(response.body);
      throw Exception('Error ${response.statusCode}: ${response.body}');
    }
  }
}


