import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {

  final TextEditingController controller = TextEditingController();

  List<Map<String, String>> messages = [];

  final String apiKey ="AIzaSyBcMISZ5_WHsvKBRQY43MwG2z5kQKu-EG8";

  Future<String> sendMessage(String message) async {
    try {

    final url = Uri.parse(
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$apiKey"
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
    {"text": message}
    ]
    }
    ]
    }),
    );

    if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data["candidates"][0]["content"]["parts"][0]["text"];
    } else {
    return "Error: Unable to get response";
    }

    } catch (e) {
    return "Something went wrong";
    }

  }

  void handleSend() async {

    String userMessage = controller.text.trim();

    if (userMessage.isEmpty) return;

    setState(() {
    messages.add({"role": "user", "text": userMessage});
    });

    controller.clear();

    String botReply = await sendMessage(userMessage);

    setState(() {
    messages.add({"role": "bot", "text": botReply});
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
    appBar: AppBar(
    title: const Text("VisionGuard AI"),
    ),

    body: Column(
    children: [

    Expanded(
    child: ListView.builder(
    itemCount: messages.length,
    itemBuilder: (context, index) {

    bool isUser = messages[index]["role"] == "user";

    return Container(
    alignment: isUser
    ? Alignment.centerRight
        : Alignment.centerLeft,
    padding: const EdgeInsets.all(10),

    child: Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
    color: isUser
    ? Colors.blue
        : Colors.grey.shade300,
    borderRadius: BorderRadius.circular(10),
    ),

    child: Text(
    messages[index]["text"] ?? "",
    style: TextStyle(
    color: isUser
    ? Colors.white
        : Colors.black,
    ),
    ),
    ),
    );
    },
    ),
    ),

    Padding(
    padding: const EdgeInsets.all(8),

    child: Row(
    children: [

    Expanded(
    child: TextField(
    controller: controller,
    decoration: const InputDecoration(
    hintText: "Ask something...",
    border: OutlineInputBorder(),
    ),
    ),
    ),

    const SizedBox(width: 8),

    IconButton(
    icon: const Icon(Icons.send),
    onPressed: handleSend,
    ),

    ],
    ),
    ),

    ],
    ),
    );

  }
}
