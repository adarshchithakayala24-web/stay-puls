import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AIConciergeScreen extends StatefulWidget {
  const AIConciergeScreen({super.key});

  @override
  State<AIConciergeScreen> createState() => _AIConciergeScreenState();
}

class _AIConciergeScreenState extends State<AIConciergeScreen> {
  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Greetings and welcome! I am your AI Premium Concierge companion. How can I perfect your luxury stay today?',
      'isMe': false,
    },
  ];
  final TextEditingController _msgController = TextEditingController();
  bool _isLoading = false;

  void _sendMessage() {
    if (_msgController.text.trim().isEmpty) return;

    final userMsg = _msgController.text.trim();
    setState(() {
      _messages.add({'text': userMsg, 'isMe': true});
      _isLoading = true;
    });
    _msgController.clear();

    // Smart AI Response Simulation for Demo
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      
      String aiResponse = "";
      if (userMsg.toLowerCase().contains("room") || userMsg.toLowerCase().contains("recommend")) {
        aiResponse = "Based on our occupancy matrix, I highly recommend our **Royal Penthouse Suite (Room 502)**. It features a stunning ocean panorama, custom smart ambient controls, and dedicated infinity spa access.";
      } else if (userMsg.toLowerCase().contains("dinner") || userMsg.toLowerCase().contains("food")) {
        aiResponse = "Certainly. The *Grand Pavilion Brasserie* is hosting custom culinary experiences tonight. Would you like me to book a candlelit table for 7:30 PM?";
      } else if (userMsg.toLowerCase().contains("amenities") || userMsg.toLowerCase().contains("spa")) {
        aiResponse = "Excellent choice. Our Oasis Infinity Wellness Spa is open from 6:00 AM to 10:00 PM. In-room booking is available; you have a standard pre-allocate 1-hour VIP therapist massage included with your Penthouse Suite.";
      } else {
        aiResponse = "I have recorded that request, and our bespoke butler systems have been alerted. Expect absolute comfort shortly.";
      }

      setState(() {
        _messages.add({'text': aiResponse, 'isMe': false});
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("AI Concierge Desk")),
      body: Column(
        children: [
          // Header info
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            color: AppColors.surface,
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  radius: 8,
                ),
                const SizedBox(width: 12),
                const Text(
                  "AI Butler Online & Listening",
                  style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['isMe'] == true;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    maxHeight: double.infinity,
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 0),
                        bottomRight: Radius.circular(isMe ? 0 : 16),
                      ),
                      border: isMe ? null : Border.all(color: AppColors.divider),
                    ),
                    child: Text(
                      msg['text'],
                      style: TextStyle(
                        color: isMe ? Colors.black : AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)),
                ),
              ),
            ),
            
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    onSubmitted: (_) => _sendMessage(),
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "Inquire about room services, luxury dining...",
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send, color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
