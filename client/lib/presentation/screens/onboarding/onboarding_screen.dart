import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _pages = [
    {
      'title':    'Just Say It,\nWe Book It',
      'subtitle': 'Type or speak your destination — our AI handles everything from search to ticket.',
      'icon':     Icons.mic_rounded,
      'color':    AppColors.primaryBlue,
    },
    {
      'title':    'Best Buses,\nBest Prices',
      'subtitle': 'AI compares hundreds of buses and picks the perfect one for your journey.',
      'icon':     Icons.directions_bus_rounded,
      'color':    AppColors.primaryTeal,
    },
    {
      'title':    'Instant Ticket,\nZero Hassle',
      'subtitle': 'Secure payments via Razorpay. Get ticket PDF on your phone instantly.',
      'icon':     Icons.confirmation_number_rounded,
      'color':    AppColors.primaryNavy,
    },
  ];

  @override
  void dispose() { _pageController.dispose(); super.dispose(); }

  Future<void> _finish() async {
    final storage = ref.read(localStorageProvider);
    await storage.setOnboarded();
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [
                  AppColors.backgroundLight,
                  AppColors.primaryBlue.withOpacity(0.05),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Skip
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _finish,
                    child: const Text('Skip', style: TextStyle(
                      fontFamily: 'Poppins', color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    )),
                  ),
                ),

                // Pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return _OnboardingPage(
                        title:    page['title'] as String,
                        subtitle: page['subtitle'] as String,
                        icon:     page['icon'] as IconData,
                        color:    page['color'] as Color,
                        isActive: index == _currentPage,
                      );
                    },
                  ),
                ),

                // Dots + Button
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      // Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (i) => AnimatedContainer(
                          duration: 300.ms,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _currentPage ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: i == _currentPage
                                ? AppColors.primaryBlue
                                : AppColors.primaryBlue.withOpacity(0.2),
                          ),
                        )),
                      ),
                      const SizedBox(height: 32),

                      // CTA Button
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.blueToTeal,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withOpacity(0.3),
                                blurRadius: 16, offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              if (_currentPage < _pages.length - 1) {
                                _pageController.nextPage(
                                  duration: 400.ms, curve: Curves.easeInOut,
                                );
                              } else {
                                _finish();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor:     Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(
                              _currentPage < _pages.length - 1 ? 'Next →' : 'Get Started 🚌',
                              style: const TextStyle(
                                fontFamily: 'Poppins', fontSize: 16,
                                fontWeight: FontWeight.w700, color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _OnboardingPage extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final bool isActive;

  const _OnboardingPage({
    required this.title, required this.subtitle, required this.icon,
    required this.color, required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration
          AnimatedScale(
            scale: isActive ? 1.0 : 0.8,
            duration: 400.ms,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color, AppColors.primaryTeal]),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: color.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Icon(icon, size: 56, color: Colors.white),
                ),
              ),
            ),
          ),

          const SizedBox(height: 48),

          // Title
          AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.0,
            duration: 400.ms,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 28,
                fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight,
                height: 1.2,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 14,
              color: AppColors.textSecondaryLight, height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}