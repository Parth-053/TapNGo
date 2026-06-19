import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../providers/providers.dart';
import '../../widgets/chat/ai_message_bubble.dart';
import '../../widgets/chat/user_message_bubble.dart';
import '../../widgets/chat/typing_indicator.dart';
import '../../widgets/chat/quick_reply_chips.dart';
import '../../widgets/chat/app_drawer.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _speech = SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(chatProvider).messages.isEmpty) {
        ref.read(chatProvider.notifier).sendMessage("Hello"); 
      }
    });
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize();
    setState(() {});
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage([String? text]) {
    final msg = text ?? _textController.text.trim();
    if (msg.isEmpty) return;
    
    _textController.clear();
    ref.read(chatProvider.notifier).sendMessage(msg);
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    ref.listen(chatProvider, (prev, next) {
      if ((prev?.messages.length ?? 0) < next.messages.length || next.isTyping) {
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimaryLight),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Image.asset(
              AppAssets.logo, 
              width: 32, height: 32,
              errorBuilder: (_, __, ___) => const Icon(Icons.directions_bus, color: AppColors.primaryBlue),
            ),
          ),
        ],
      ),
      body: chatState.isLoadingSession 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
        : Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: chatState.messages.length + (chatState.isTyping ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == chatState.messages.length) {
                      return const TypingIndicator().animate().fadeIn();
                    }
                    final msg = chatState.messages[i];
                    return msg.role == 'user'
                        // FIX: Changed from msg.content to msg
                        ? UserMessageBubble(message: msg).animate().fadeIn().slideY(begin: 0.1, end: 0)
                        : AiMessageBubble(message: msg).animate().fadeIn().slideY(begin: 0.1, end: 0);
                  },
                ),
              ),

              if (chatState.messages.length <= 2 && chatState.suggestions.isNotEmpty)
                QuickReplyChips(
                  // FIX: Changed parameter to 'replies' and mapped Map to String
                  replies: chatState.suggestions.map((s) => s['text'] as String).toList(),
                  onTap: _sendMessage,
                ),

              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withValues(alpha: 0.05),
                      blurRadius: 20, offset: const Offset(0, -5),
                    )
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.inputFillLight,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextField(
                                  controller: _textController,
                                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
                                  decoration: const InputDecoration(
                                    hintText: 'Where do you want to go?',
                                    hintStyle: TextStyle(color: AppColors.textHintLight),
                                    border: InputBorder.none,
                                  ),
                                  onSubmitted: (_) => _sendMessage(),
                                ),
                              ),
                              if (_speechAvailable)
                                GestureDetector(
                                  onTapDown: (_) async {
                                    setState(() => _isListening = true);
                                    await _speech.listen(onResult: (res) {
                                      _textController.text = res.recognizedWords;
                                    });
                                  },
                                  onTapUp: (_) async {
                                    setState(() => _isListening = false);
                                    await _speech.stop();
                                    if (_textController.text.isNotEmpty) _sendMessage();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _isListening ? Colors.red.withValues(alpha: 0.1) : Colors.transparent,
                                    ),
                                    child: Icon(
                                      _isListening ? Icons.mic : Icons.mic_none_rounded,
                                      color: _isListening ? Colors.red : AppColors.primaryBlue,
                                      size: 22,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _sendMessage(),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            gradient: AppColors.blueToTeal,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
    );
  }
}