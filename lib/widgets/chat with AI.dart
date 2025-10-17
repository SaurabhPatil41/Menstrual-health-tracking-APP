import 'package:flutter/material.dart';

class ChatWithAIPage extends StatefulWidget {
  const ChatWithAIPage({super.key});

  @override
  _ChatWithAIPageState createState() => _ChatWithAIPageState();
}

class _ChatWithAIPageState extends State<ChatWithAIPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, String>> messages = [];

  // Predefined FAQ key-value pairs for a menstrual cycle chatbot
  final Map<String, String> faq = {
    "what is a menstrual cycle?":
        "A menstrual cycle is a monthly process during which the uterus prepares for a possible pregnancy.",
    "how long is a menstrual cycle?":
        "The average menstrual cycle is about 28 days, though it can vary between 21 to 35 days.",
    "what are the phases of a menstrual cycle?":
        "The menstrual cycle is typically divided into the follicular phase, ovulation, and the luteal phase.",
    "what causes irregular menstrual cycles?":
        "Irregular cycles can result from stress, hormonal imbalances, or underlying health issues.",
    "what is pms?":
        "PMS, or premenstrual syndrome, includes symptoms such as mood swings, bloating, and irritability before menstruation.",
    "how can i alleviate menstrual cramps?":
        "Using a heating pad, taking over-the-counter pain relievers, and gentle exercise can help reduce cramps.",
    "what are common symptoms of menstruation?":
        "Common symptoms include cramps, bloating, mood changes, and fatigue.",
    "when should i see a doctor about my menstrual cycle?":
        "If your cycles are consistently irregular or if you experience severe pain or heavy bleeding, consult a doctor.",
    "can stress affect my menstrual cycle?":
        "Yes, high stress levels can disrupt hormonal balance and affect your cycle.",
    "what is ovulation?":
        "Ovulation is the phase when an egg is released from the ovary, usually occurring mid-cycle.",
    "how can i track my menstrual cycle?":
        "You can track your cycle using calendars or dedicated mobile apps for menstrual tracking.",
    "what is endometriosis?":
        "Endometriosis is a condition where tissue similar to the uterine lining grows outside the uterus, often causing pain.",
    "what causes heavy menstrual bleeding?":
        "Heavy bleeding can be caused by hormonal imbalances, fibroids, or other medical conditions.",
    "can diet influence my menstrual cycle?":
        "A balanced diet plays a role in maintaining hormonal balance and a regular cycle.",
    "what is amenorrhea?":
        "Amenorrhea refers to the absence of menstruation and can be either primary or secondary.",
    "how can i manage menstrual-related mood swings?":
        "Techniques such as regular exercise, proper sleep, and stress management can help.",
    "what are common treatments for menstrual pain?":
        "Over-the-counter pain relievers, hormonal therapies, and lifestyle adjustments are common treatments.",
    "can i get pregnant during my menstrual cycle?":
        "While less likely, pregnancy can occur if unprotected sex happens during your cycle.",
    "what is dysmenorrhea?":
        "Dysmenorrhea refers to the painful cramps that occur during menstruation.",
    "are menstrual cycles the same for every woman?":
        "No, menstrual cycles vary among women in terms of length and symptom intensity.",
    "what is a regular menstrual cycle?":
        "A regular cycle usually ranges from 21 to 35 days.",
    "how does exercise affect menstruation?":
        "Moderate exercise can help regulate your cycle, though excessive exercise might cause disruptions.",
    "can hormonal birth control affect my cycle?":
        "Yes, hormonal birth control can regulate or modify the menstrual cycle.",
    "what are the benefits of tracking my menstrual cycle?":
        "Tracking helps you understand your cycle, identify patterns, and notice any irregularities early.",
    "can sleep affect my menstrual cycle?":
        "Adequate sleep is essential for hormonal balance and maintaining a regular cycle."
  };

  // Helper function to normalize strings: removes punctuation, extra spaces, and converts to lowercase.
  String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // Function to handle sending messages with inline FAQ matching logic.
  void _sendMessage() {
    if (_controller.text.isEmpty) return;
    String userMsg = _controller.text;

    // Add user's message
    setState(() {
      messages.add({'role': 'user', 'message': userMsg});
      _controller.clear();
    });

    // Normalize the user's message
    String normalizedQuery = normalize(userMsg);
    String response = "";

    // Loop through FAQ keys and compare normalized versions
    for (var key in faq.keys) {
      if (normalize(key) == normalizedQuery) {
        response = faq[key]!;
        break;
      }
    }

    // If no match is found, use a default response
    if (response.isEmpty) {
      response =
          "Sorry, I don't have an answer for that question. Please ask another question related to the menstrual cycle.";
    }

    // Add AI's (FAQ) response
    setState(() {
      messages.add({'role': 'ai', 'message': response});
    });
  }

  // Widget to display a single chat message.
  Widget _buildMessage(Map<String, String> message) {
    return Align(
      alignment: message['role'] == 'user'
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 10.0),
        decoration: BoxDecoration(
          color: message['role'] == 'user' ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Text(
          message['message']!,
          style: TextStyle(
            color: message['role'] == 'user' ? Colors.white : Colors.black,
            fontSize: 16.0,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat with AI"),
        backgroundColor: Colors.pink,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) => _buildMessage(messages[index]),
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
                      hintText: "Ask a menstrual cycle question...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                        borderSide: const BorderSide(color: Colors.pink),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.pink),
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
