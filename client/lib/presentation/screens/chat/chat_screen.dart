import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/chat/ai_message_bubble.dart';
import '../../widgets/chat/user_message_bubble.dart';
import '../../widgets/chat/typing_indicator.dart';
import '../../widgets/chat/quick_reply_chips.dart';
import '../../widgets/bus/bus_card.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) => _showGreeting());
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize();
    setState(() {});
  }

  void _showGreeting() {
    final chatState = ref.read(chatProvider);
    if (chatState.messages.isEmpty) {
      ref.read(chatProvider.notifier).sendMessage(AppStrings.chatGreeting);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = preset ?? _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    await ref.read(chatProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  void _startListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voice input not available')),
      );
      return;
    }
    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        _textController.text = result.recognizedWords;
        if (result.finalResult) {
          setState(() => _isListening = false);
          _sendMessage();
        }
      },
      localeId: 'hi_IN', // Hindi + English support
    );
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final isDark    = Theme.of(context).brightness == Brightness.dark;

    // Auto scroll on new messages
    if (chatState.messages.isNotEmpty) _scrollToBottom();

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: _buildAppBar(isDark),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: chatState.messages.isEmpty
                ? _buildEmptyState(chatState)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: chatState.messages.length + (chatState.isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == chatState.messages.length) {
                        return const TypingIndicator();
                      }
                      final msg = chatState.messages[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Message bubble
                          msg.isUser
                              ? UserMessageBubble(message: msg)
                              : AiMessageBubble(message: msg),

                          // Bus Cards (if action == SHOW_BUS_RESULTS)
                          if (!msg.isUser && msg.hasBuses)
                            _buildBusCards(msg.buses!, msg.travelDate),

                          // Quick Replies
                          if (!msg.isUser &&
                              msg.quickReplies != null &&
                              msg.quickReplies!.isNotEmpty &&
                              index == chatState.messages.length - 1)
                            QuickReplyChips(
                              replies: msg.quickReplies!,
                              onTap:   _sendMessage,
                            ),
                        ],
                      );
                    },
                  ),
          ),

          // Input Bar
          _buildInputBar(isDark, chatState.isTyping),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.blueToTeal,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(6),
            child: Image.asset(
              AppAssets.logo,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.directions_bus_rounded, size: 18, color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TapNGo AI',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
                  fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
              Row(children: [
                Container(width: 6, height: 6,
                  decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                const Text('Online',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                    color: AppColors.success)),
              ]),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: AppColors.primaryBlue),
          onPressed: _openManualSearch,
          tooltip: 'Manual Search',
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: AppColors.primaryBlue),
          onPressed: () => ref.read(chatProvider.notifier).clearChat(),
          tooltip: 'New Chat',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildEmptyState(chatState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),

          // AI Avatar
          Container(
            width: 80, height: 80,
            decoration: const BoxDecoration(
              gradient: AppColors.blueToTeal,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 36),
          ).animate().fadeIn().scale(),

          const SizedBox(height: 16),

          const Text('Hello! I\'m TapNGo AI 👋',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
              fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 8),
          
          // Added const here to fix the lint warning
          const Text('Your smart bus booking companion.\nJust tell me where you want to go!',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
              color: AppColors.textSecondaryLight, height: 1.5),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 32),

          // Suggestions
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Try saying...',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight,
                letterSpacing: 0.5)),
          ),
          const SizedBox(height: 12),

          ...chatState.suggestions.asMap().entries.map((e) {
            final s = e.value;
            return _SuggestionCard(
              emoji: s['emoji'] ?? '🚌',
              text:  s['text'] ?? '',
              delay: (e.key * 100).ms,
              onTap: () => _sendMessage(s['text']),
            );
          }).toList(),

          if (chatState.suggestions.isEmpty)
            ...[
              _SuggestionCard(emoji: '🚌', text: 'Book AC sleeper from Ahmedabad to Jaipur tomorrow night', delay: 0.ms, onTap: () => _sendMessage('Book AC sleeper from Ahmedabad to Jaipur tomorrow night')),
              _SuggestionCard(emoji: '💰', text: 'Find cheapest bus to Surat today', delay: 100.ms, onTap: () => _sendMessage('Find cheapest bus to Surat today')),
              _SuggestionCard(emoji: '🌙', text: 'Night bus to Mumbai this weekend', delay: 200.ms, onTap: () => _sendMessage('Night bus to Mumbai this weekend')),
              _SuggestionCard(emoji: '📋', text: 'Show my recent bookings', delay: 300.ms, onTap: () => _sendMessage('Show my recent bookings')),
            ],
        ],
      ),
    );
  }

  Future<void> _openManualSearch() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ManualSearchSheet(),
    );
  }

  Widget _buildBusCards(List<BusModel> buses, String? travelDate) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: buses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          return BusCard(
            bus: buses[index],
            onTap: () {
              ref.read(busProvider.notifier).selectBus(
                buses[index],
                travelDate: travelDate ?? DateTime.now().toIso8601String().split('T')[0],
              );
              context.push(AppRoutes.seatSelection);
            },
          );
        },
      ),
    );
  }

  Widget _buildInputBar(bool isDark, bool isTyping) {
    return Container(
      color: isDark ? AppColors.surfaceDark : Colors.white,
      padding: EdgeInsets.only(
        left: 16, right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Voice Button
            GestureDetector(
              onLongPress:     _startListening,
              onLongPressEnd:  (_) => _stopListening(),
              child: AnimatedContainer(
                duration: 200.ms,
                width: 44, height: 44,
                decoration: BoxDecoration(
                  gradient:     _isListening ? const LinearGradient(colors: [AppColors.error, Colors.red])
                                             : AppColors.blueToTeal,
                  shape:        BoxShape.circle,
                  boxShadow: [BoxShadow(
                    color: (_isListening ? AppColors.error : AppColors.primaryBlue).withValues(alpha: 0.3), // Updated to withValues
                    blurRadius: 8, offset: const Offset(0, 2),
                  )],
                ),
                child: Icon(
                  _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white, size: 20,
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Text Input
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color:        isDark ? AppColors.inputFillDark : AppColors.inputFillLight,
                  borderRadius: BorderRadius.circular(24),
                  border:       Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.2), width: 1, // Updated to withValues
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  enabled:    !isTyping,
                  maxLines:   4,
                  minLines:   1,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 14,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  decoration: InputDecoration(
                    hintText:        _isListening ? '🎤 Listening...' : AppStrings.chatHint,
                    hintStyle:       const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                                       color: AppColors.textHintLight),
                    border:          InputBorder.none,
                    contentPadding:  const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Send Button
            GestureDetector(
              onTap: isTyping ? null : _sendMessage,
              child: AnimatedContainer(
                duration: 200.ms,
                width: 44, height: 44,
                decoration: BoxDecoration(
                  gradient:     isTyping
                      ? const LinearGradient(colors: [AppColors.textHintLight, AppColors.textHintLight])
                      : AppColors.blueToTeal,
                  shape:        BoxShape.circle,
                  boxShadow: [BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: isTyping ? 0 : 0.3), // Updated to withValues
                    blurRadius: 8, offset: const Offset(0, 2),
                  )],
                ),
                child: Icon(
                  isTyping ? Icons.hourglass_top_rounded : Icons.send_rounded,
                  color: Colors.white, size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final String emoji, text;
  final Duration delay;
  final VoidCallback onTap;

  const _SuggestionCard({
    required this.emoji, required this.text,
    required this.delay, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: AppColors.borderLight),
          boxShadow: [BoxShadow(
            color:      AppColors.primaryBlue.withValues(alpha: 0.04), // Updated to withValues
            blurRadius: 8, offset: const Offset(0, 2),
          )],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.textPrimaryLight, fontWeight: FontWeight.w500)),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textSecondaryLight),
          ],
        ),
      ),
    ).animate().fadeIn(delay: delay).slideX(begin: 0.1, end: 0);
  }
}

// ─── Manual Search Bottom Sheet ─────────────────────────────────────────────
class _ManualSearchSheet extends ConsumerStatefulWidget {
  const _ManualSearchSheet();
  @override
  ConsumerState<_ManualSearchSheet> createState() => _ManualSearchSheetState();
}

class _ManualSearchSheetState extends ConsumerState<_ManualSearchSheet> {
  final _sourceCtrl = TextEditingController();
  final _destCtrl   = TextEditingController();
  DateTime _date = DateTime.now();
  bool _isSearching = false;
  String? _error;

  @override
  void dispose() {
    _sourceCtrl.dispose(); _destCtrl.dispose();
    super.dispose();
  }

  void _swap() {
    final temp = _sourceCtrl.text;
    _sourceCtrl.text = _destCtrl.text;
    _destCtrl.text = temp;
    setState(() {});
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primaryBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _search() async {
    final source = _sourceCtrl.text.trim();
    final dest   = _destCtrl.text.trim();
    if (source.isEmpty || dest.isEmpty) {
      setState(() => _error = 'Please enter both source and destination');
      return;
    }
    setState(() { _isSearching = true; _error = null; });

    try {
      final travelDate = DateFormat('yyyy-MM-dd').format(_date);
      final buses = await ref.read(busRepositoryProvider).searchBuses(
        source: source, destination: dest, travelDate: travelDate,
      );

      if (!mounted) return;
      Navigator.pop(context); // close sheet

      // ignore: use_build_context_synchronously
      context.push(AppRoutes.busResults, extra: {'buses': buses, 'travelDate': travelDate});
    } catch (e) {
      if (!mounted) return;
      setState(() { _isSearching = false; _error = 'Search failed. Please try again.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight, borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),

            const Text('Search Buses Manually',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
                fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
            const SizedBox(height: 18),

            // Source / Destination with swap
            Stack(
              alignment: Alignment.centerRight,
              children: [
                Column(
                  children: [
                    TextField(
                      controller: _sourceCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'From', hintText: 'e.g. Ahmedabad',
                        prefixIcon: Icon(Icons.trip_origin_rounded, size: 18, color: AppColors.primaryTeal),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _destCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'To', hintText: 'e.g. Jaipur',
                        prefixIcon: Icon(Icons.location_on_rounded, size: 18, color: AppColors.error),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 4,
                  child: GestureDetector(
                    onTap: _swap,
                    child: Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(
                        gradient: AppColors.blueToTeal, shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.3), blurRadius: 8)], // Updated to withValues
                      ),
                      child: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Date picker
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.inputFillLight, borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primaryBlue),
                    const SizedBox(width: 12),
                    Text(DateFormat('dd MMM yyyy, EEEE').format(_date),
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
                        fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textHintLight),
                  ],
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.error)),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.blueToTeal, borderRadius: BorderRadius.circular(14)),
                child: ElevatedButton(
                  onPressed: _isSearching ? null : _search,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSearching
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Search Buses',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
