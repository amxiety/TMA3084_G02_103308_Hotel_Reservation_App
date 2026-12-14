
import 'package:material_ui/material_ui.dart';
import 'package:firebase_ai/firebase_ai.dart';

const Color aiGreen = Color(0xFF244C3A);

class AiAssistantPage extends StatefulWidget {
  final Future<String?> Function(String question)? onAsk;

  const AiAssistantPage({
    super.key,
    this.onAsk,
  });

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final TextEditingController _questionController =
      TextEditingController();

  GenerativeModel? _model;

  String answer = '';
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    // Use the real Gemini model when no mock callback is provided.
    if (widget.onAsk == null) {
      _model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.5-flash-lite',
      );
    }
  }

  Future<void> askGemini() async {
    final question = _questionController.text.trim();

    if (question.isEmpty) return;

    setState(() {
      isLoading = true;
      answer = '';
      errorMessage = null;
    });

    try {
      String? responseText;

      // Use mock response during automated testing.
      if (widget.onAsk != null) {
        responseText = await widget.onAsk!(question);
      } else {
        final response = await _model!.generateContent([
          Content.text(
            'You are LUMA STAY hotel assistant. '
            'Help guests with hotel rooms and reservations. '
            'Our rooms are Deluxe Garden Room RM280, '
            'Premium Suite RM450, and Cozy Standard Room RM180. '
            'Answer clearly and politely. '
            'Guest question: $question',
          ),
        ]);

        responseText = response.text;
      }

      if (!mounted) return;

      setState(() {
        answer = responseText ?? 'No response received.';
      });
    } catch (e) {
      debugPrint('GEMINI ERROR: $e');

      if (!mounted) return;

      setState(() {
        errorMessage = 'Gemini Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5EF),
      appBar: AppBar(
        title: const Text(
          'LUMA AI Assistant',
          style: TextStyle(
            color: aiGreen,
            fontWeight: FontWeight.bold,
            fontFamily: 'Georgia',
          ),
        ),
        backgroundColor: const Color(0xFFF7F5EF),
        iconTheme: const IconThemeData(color: aiGreen),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How can I help you today?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: aiGreen,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Ask me anything about LUMA STAY.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _questionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g. Which room is the cheapest?',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : askGemini,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Ask Gemini'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: aiGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(color: aiGreen),
              ),

            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),

            if (answer.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      answer,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
