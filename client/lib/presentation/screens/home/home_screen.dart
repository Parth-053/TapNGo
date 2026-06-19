import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../chat/chat_screen.dart';
import '../bookings/my_bookings_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  final _screens = const [
    ChatScreen(),
    MyBookingsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryNavy.withOpacity(0.08),
              blurRadius: 20, offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon:      Icons.chat_bubble_rounded,
                  iconOutline: Icons.chat_bubble_outline_rounded,
                  label:     'Chat',
                  isSelected: _selectedIndex == 0,
                  onTap:     () => setState(() => _selectedIndex = 0),
                ),
                _NavItem(
                  icon:        Icons.confirmation_number_rounded,
                  iconOutline: Icons.confirmation_number_outlined,
                  label:       'Bookings',
                  isSelected:  _selectedIndex == 1,
                  onTap:       () => setState(() => _selectedIndex = 1),
                ),
                _NavItem(
                  icon:        Icons.person_rounded,
                  iconOutline: Icons.person_outline_rounded,
                  label:       'Profile',
                  isSelected:  _selectedIndex == 2,
                  onTap:       () => setState(() => _selectedIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, iconOutline;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon, required this.iconOutline, required this.label,
    required this.isSelected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:        onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color:        isSelected ? AppColors.primaryBlue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? icon : iconOutline,
              color:  isSelected ? AppColors.primaryBlue : AppColors.textSecondaryLight,
              size:   24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily:  'Poppins',
                fontSize:    11,
                fontWeight:  isSelected ? FontWeight.w600 : FontWeight.w400,
                color:       isSelected ? AppColors.primaryBlue : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}