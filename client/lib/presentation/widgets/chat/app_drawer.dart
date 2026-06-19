import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user            = ref.watch(authProvider).user;
    final historyAsync    = ref.watch(chatHistoryListProvider);
    final currentSessionId = ref.watch(chatProvider.select((s) => s.sessionId));

    return Drawer(
      backgroundColor: Colors.white,
      width: MediaQuery.of(context).size.width * 0.82,
      child: SafeArea(
        child: Column(
          children: [
            const _Header(), // FIX: Added const
            const _NewChatButton(), // FIX: Added const

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Recent Chats',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 11.5,
                    fontWeight: FontWeight.w700, color: AppColors.textSecondaryLight,
                    letterSpacing: 0.4)),
              ),
            ),

            Expanded(
              child: historyAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(color: AppColors.primaryBlue, strokeWidth: 2.4)),
                  ),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.wifi_off_rounded, size: 16, color: AppColors.textHintLight),
                        SizedBox(width: 8),
                        Text('Could not load chats',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
                            color: AppColors.textSecondaryLight)),
                      ]),
                      TextButton(
                        onPressed: () => ref.invalidate(chatHistoryListProvider),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                        child: const Text('Retry',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.primaryBlue)),
                      ),
                    ],
                  ),
                ),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text('No previous chats yet',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
                          color: AppColors.textSecondaryLight)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: sessions.length,
                    itemBuilder: (context, i) {
                      final session = sessions[i];
                      return _HistoryTile(
                        session:  session,
                        isActive: session.sessionId == currentSessionId,
                        onTap: () {
                          Navigator.pop(context);
                          ref.read(chatProvider.notifier).loadSession(session.sessionId);
                        },
                      );
                    },
                  );
                },
              ),
            ),

            _BottomSection(user: user),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(); // FIX: Added const constructor

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            padding: const EdgeInsets.all(7),
            child: Image.asset(
              AppAssets.logo,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          const Text('TapNGo',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 18,
              fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }
}

class _NewChatButton extends ConsumerWidget {
  const _NewChatButton(); // FIX: Added const constructor

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            ref.read(chatProvider.notifier).clearChat();
            Navigator.pop(context);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color:        AppColors.primaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border:       Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryBlue, size: 18),
                SizedBox(width: 9),
                Text('New Chat',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
                    fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final ChatSessionSummary session;
  final bool isActive;
  final VoidCallback onTap;

  const _HistoryTile({required this.session, required this.isActive, required this.onTap});

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24)   return '${diff.inHours}h';
    if (diff.inDays == 1)    return 'Yesterday';
    if (diff.inDays < 7)     return '${diff.inDays}d';
    return DateFormat('dd MMM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color:        isActive ? AppColors.primaryBlue.withValues(alpha: 0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap:        onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 16,
                  color: isActive ? AppColors.primaryBlue : AppColors.textSecondaryLight),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(session.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? AppColors.primaryBlue : AppColors.textPrimaryLight)),
                ),
                const SizedBox(width: 6),
                Text(_relativeTime(session.lastMessageAt),
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.textHintLight)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomSection extends StatelessWidget {
  final UserModel? user;
  const _BottomSection({required this.user});

  @override
  Widget build(BuildContext context) {
    // FIX: Null safety handling for photoUrl
    final photoUrl = user?.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;
    final userName = user?.name ?? 'Profile';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        ListTile(
          onTap: () { Navigator.pop(context); context.push(AppRoutes.myBookings); },
          leading: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.confirmation_number_outlined, color: AppColors.primaryTeal, size: 19),
          ),
          title: const Text('My Bookings',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
              fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
        ),
        ListTile(
          onTap: () { Navigator.pop(context); context.push(AppRoutes.profile); },
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
            backgroundImage: hasPhoto ? CachedNetworkImageProvider(photoUrl) : null,
            child: hasPhoto 
                ? null
                : Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                    style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue, fontSize: 13),
                  ),
          ),
          title: Text(userName,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
              fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
          subtitle: const Text('View Profile',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondaryLight)),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}