import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../providers/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16))), // Added const here
        title: const Text('Logout', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondaryLight))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(fontFamily: 'Poppins',
              color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) context.go(AppRoutes.login);
    }
  }

  Future<void> _emailSupport() async {
    final uri = Uri(scheme: 'mailto', path: 'support@tapngo.com',
      queryParameters: {'subject': 'TapNGo Support Request'});
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('Profile',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryLight)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // User Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2), // Updated to withValues
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2), // Updated to withValues
                  ),
                  child: ClipOval(
                    child: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                        ? CachedNetworkImage(
                            imageUrl: user.photoUrl!, fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => _initials(user.name),
                          )
                        : _initials(user?.name ?? 'U'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'TapNGo User',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 17,
                          fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 3),
                      if (user?.phone != null)
                        Text(user!.phone!, style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 12.5, color: Colors.white.withValues(alpha: 0.85))), // Updated to withValues
                      if (user?.email != null && !user!.email.contains('.temp'))
                        Text(user.email, style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 11.5, color: Colors.white.withValues(alpha: 0.75))), // Updated to withValues
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _sectionLabel('Preferences'),
          _menuCard([
            _SwitchTile(
              icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              iconColor: AppColors.primaryBlue,
              title: 'Dark Mode',
              value: isDark,
              onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
            ),
          ]),

          const SizedBox(height: 20),

          _sectionLabel('Account'),
          _menuCard([
            _MenuTile(
              icon: Icons.confirmation_number_outlined, iconColor: AppColors.primaryTeal,
              title: 'My Bookings',
              onTap: () => context.push(AppRoutes.myBookings),
            ),
            _MenuTile(
              icon: Icons.support_agent_rounded, iconColor: AppColors.info,
              title: 'Help & Support',
              onTap: _emailSupport,
            ),
            _MenuTile(
              icon: Icons.info_outline_rounded, iconColor: AppColors.textSecondaryLight,
              title: 'About TapNGo',
              onTap: () => _showAbout(context),
            ),
          ]),

          const SizedBox(height: 20),

          _menuCard([
            _MenuTile(
              icon: Icons.logout_rounded, iconColor: AppColors.error,
              title: 'Logout', titleColor: AppColors.error,
              onTap: () => _logout(context, ref),
              showArrow: false,
            ),
          ]),

          const SizedBox(height: 24),

          const Center(
            // String interpolation of const variables is also const in Dart
            child: Text('${AppStrings.appName} v1.0.0',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textHintLight)),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _initials(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return Center(
      child: Text(initial, style: const TextStyle(fontFamily: 'Poppins',
        fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Text(text, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
      fontWeight: FontWeight.w700, color: AppColors.textSecondaryLight, letterSpacing: 0.3)),
  );

  Widget _menuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: List.generate(children.length * 2 - 1, (i) {
          if (i.isOdd) return const Divider(height: 1, indent: 56);
          return children[i ~/ 2];
        }),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16))), // Added const here
        title: const Text('About TapNGo', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: const Text(
          'TapNGo is your AI booking companion for hassle-free bus travel across India. '
          'Just chat or speak — we handle search, seats, payment, and tickets.',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(fontFamily: 'Poppins', color: AppColors.primaryBlue))),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;
  final bool showArrow;

  const _MenuTile({
    required this.icon, required this.iconColor, required this.title,
    required this.onTap, this.titleColor, this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1), // Updated to withValues
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 19),
      ),
      title: Text(title, style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
        fontWeight: FontWeight.w600, color: titleColor ?? AppColors.textPrimaryLight)),
      trailing: showArrow
          ? const Icon(Icons.chevron_right_rounded, color: AppColors.textHintLight)
          : null,
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon, required this.iconColor, required this.title,
    required this.value, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1), // Updated to withValues
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 19),
      ),
      title: Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
        fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
      trailing: Switch.adaptive(
        value: value, onChanged: onChanged, activeColor: AppColors.primaryBlue,
      ),
    );
  }
}
