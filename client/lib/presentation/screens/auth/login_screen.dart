import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/router/app_router.dart';
import '../../providers/providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  bool _isPhoneLoading   = false;
  bool _showPhone        = false;

  @override
  void dispose() { 
    _phoneController.dispose(); 
    super.dispose(); 
  }

  Future<void> _googleSignIn() async {
    final success = await ref.read(authProvider.notifier).signInWithGoogle();
    if (success && mounted) context.go(AppRoutes.home);
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid 10-digit number')),
      );
      return;
    }
    setState(() => _isPhoneLoading = true);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber:      '+91$phone',
        timeout:          const Duration(seconds: 60),
        verificationCompleted: (cred) async {
          await FirebaseAuth.instance.signInWithCredential(cred);
          if (mounted) {
            context.push(AppRoutes.otp, extra: {
              'phone': '+91$phone',
              'verificationId': 'auto_verified', // Custom flag
            });
          }
        },
        verificationFailed: (e) {
          setState(() => _isPhoneLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message ?? 'Verification failed')),
          );
        },
        codeSent: (verificationId, _) {
          setState(() => _isPhoneLoading = false);
          // FIX: Passing verificationId to the OTP screen
          context.push(AppRoutes.otp, extra: {
            'phone': '+91$phone',
            'verificationId': verificationId,
          });
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (e) {
      setState(() => _isPhoneLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      body: Stack(
        children: [
          // Top gradient header
          Positioned(
            top: 0, left: 0, right: 0, height: 320,
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft:  Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Logo + Title
                  Column(
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2), // Updated
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          AppAssets.logo,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.directions_bus_rounded,
                            size: 44, color: Colors.white,
                          ),
                        ),
                      ).animate().fadeIn(duration: 500.ms).scale(),

                      const SizedBox(height: 16),

                      const Text(
                        AppStrings.appName,
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 28,
                          fontWeight: FontWeight.w800, color: Colors.white,
                        ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 4),

                      Text(
                        AppStrings.appTagline,
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8), // Updated
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Auth Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color:  AppColors.primaryNavy.withValues(alpha: 0.12), // Updated
                            blurRadius: 30, offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Sign in to continue',
                            style: TextStyle(
                              fontFamily: 'Poppins', fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryLight,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Book buses with just a voice or a tap',
                            style: TextStyle(
                              fontFamily: 'Poppins', fontSize: 13,
                              color: AppColors.textSecondaryLight,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 28),

                          // Google Sign In
                          _SocialButton(
                            onTap:      _googleSignIn,
                            isLoading:  auth.isLoading,
                            icon:       Icons.g_mobiledata_rounded,
                            label:      AppStrings.continueGoogle,
                            color:      const Color(0xFF4285F4),
                          ),

                          const SizedBox(height: 16),

                          // Divider
                          const Row(children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'or',
                                style: TextStyle(
                                  color: AppColors.textSecondaryLight,
                                  fontFamily: 'Poppins', 
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(child: Divider()),
                          ]),

                          const SizedBox(height: 16),

                          // Phone button / Input
                          if (!_showPhone)
                            _SocialButton(
                              onTap:     () => setState(() => _showPhone = true),
                              isLoading: false,
                              icon:      Icons.phone_android_rounded,
                              label:     AppStrings.continuePhone,
                              color:     AppColors.primaryTeal,
                            )
                          else ...[
                            // Phone Input
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                decoration: BoxDecoration(
                                  color:        AppColors.inputFillLight,
                                  borderRadius: BorderRadius.circular(14),
                                  border:       Border.all(color: AppColors.borderLight),
                                ),
                                child: const Text('+91',
                                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryLight)),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller:   _phoneController,
                                  keyboardType: TextInputType.phone,
                                  maxLength:    10,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  decoration: const InputDecoration(
                                    hintText:    '10-digit mobile number',
                                    counterText: '',
                                  ),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient:     AppColors.blueToTeal,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ElevatedButton(
                                  onPressed:   _isPhoneLoading ? null : _sendOtp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor:     Colors.transparent,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  child: _isPhoneLoading
                                      ? const SizedBox(width: 20, height: 20,
                                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                      : const Text('Send OTP',
                                          style: TextStyle(fontFamily: 'Poppins',
                                            fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                                ),
                              ),
                            ),
                          ],

                          if (auth.error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              auth.error!,
                              style: const TextStyle(color: AppColors.error,
                                fontFamily: 'Poppins', fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'By continuing, you agree to our Terms & Privacy Policy',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 11,
                      color: AppColors.textSecondaryLight,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isLoading;
  final IconData icon;
  final String label;
  final Color color;

  const _SocialButton({
    required this.onTap, required this.isLoading, required this.icon,
    required this.label, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:       isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding:    const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: color.withValues(alpha: 0.3), width: 1.5), // Updated
          color:        color.withValues(alpha: 0.05), // Updated
        ),
        child: isLoading
            ? Center(child: SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: color, strokeWidth: 2)))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 22),
                  const SizedBox(width: 10),
                  Text(label, style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                    fontSize: 14, color: AppColors.textPrimaryLight,
                  )),
                ],
              ),
      ),
    );
  }
}
