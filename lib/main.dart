import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/llm_service.dart';

void main() {
  runApp(const XahiApp());
}

class XahiApp extends StatelessWidget {
  const XahiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xahi AI Agent',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.tealAccent,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const ChatScreen(),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final LlmService _llmService = LlmService();
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  String _status = "Xahi शुरू हो रहा है...";
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _setupXahi();
  }

  Future<void> _setupXahi() async {
    // फोन की स्टोरेज परमिशन मांगें ताकि Xahi/assets/models पढ़ा जा सके
    await Permission.manageExternalStorage.request();
    await Permission.storage.request();

    final statusMsg = await _llmService.initModel();
    setState(() {
      _status = statusMsg;
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || _isGenerating) return;

    setState(() {
      _messages.add({"role": "user", "text": text});
      _messages.add({"role": "xahi", "text": ""});
      _isGenerating = true;
      _controller.clear();
    });

    _llmService.askXahi(text).listen(
      (token) {
        setState(() {
          _messages.last["text"] = (_messages.last["text"] ?? "") + token;
        });
      },
      onDone: () {
        setState(() {
          _isGenerating = false;
        });
      },
      onError: (err) {
        setState(() {
          _messages.last["text"] = "Error: $err";
          _isGenerating = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Xahi • Personal Agent"),
        backgroundColor: const Color(0xFF1E1E1E),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: Colors.teal.withOpacity(0.2),
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.tealAccent),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.teal[700] : const Color(0xFF262626),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(msg["text"] ?? ""),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Xahi से कुछ पूछें...",
                      filled: true,
                      fillColor: const Color(0xFF1E1E1E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.tealAccent),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
