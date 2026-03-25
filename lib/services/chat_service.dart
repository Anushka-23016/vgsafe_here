import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  static const String apiKey = "AIzaSyA_p1CjL0aHwuD375Lp3QfoKEiYf2vIom4";

  static Future<String> sendMessage(String message) async {

    final url = Uri.parse(
      // ✅ THIS IS THE CORRECT ENDPOINT FOR AI STUDIO KEY
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$apiKey",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                "You are an eye care assistant. Answer only eye-related questions in simple language.\n\nUser: $message"
              }
            ]
          }
        ]
      }),
    );

    // 🔥 DEBUG PRINT (IMPORTANT)
    print(response.body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["candidates"][0]["content"]["parts"][0]["text"];
    } else {
      return "Error ${response.statusCode}: ${response.body}";
    }
  }
}