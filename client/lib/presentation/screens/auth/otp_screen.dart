// ── otp_screen.dart ────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/providers.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  final String verificationId; 

  const OtpScreen({super.key, required this.phone, required this.verificationId});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  int _resendTimer = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() async {
    while (_resendTimer > 0 && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => _resendTimer--);
    }
  }

  Future<void> _verify() async {
    if (_otpController.text.length < 6) return;
    setState(() => _isLoading = true);
    
    try {
      if (widget.verificationId == 'auto_verified') {
        // Handled automatically by Android
        context.go(AppRoutes.home);
        return;
      }
      
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId, 
        smsCode: _otpController.text,
      );
      
      final user = await FirebaseAuth.instance.signInWithCredential(credential);
      final token = await user.user!.getIdToken();
      
      // FIX: Yahan token ke sath widget.phone pass kar diya hai backend validation ke liye
      final success = await ref.read(authProvider.notifier).verifyOtp(token!, widget.phone);
      
      if (success && mounted) {
        context.go(AppRoutes.home);
      } else if (mounted) {
        // Agar backend validation fail hoti hai toh loading band karein
        setState(() => _isLoading = false);
        final authState = ref.read(authProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authState.error ?? 'Verification failed')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid OTP: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Verify OTP'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text('OTP sent to ${widget.phone}',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
                color: AppColors.textSecondaryLight)),
            const SizedBox(height: 32),

            // OTP Input
            TextFormField(
              controller:  _otpController,
              keyboardType: TextInputType.number,
              maxLength:   6,
              textAlign:   TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 24,
                fontWeight: FontWeight.w700, letterSpacing: 12),
              decoration: InputDecoration(
                hintText:    '- - - - - -',
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
                ),
              ),
              onChanged: (v) { if (v.length == 6) _verify(); },
            ),

            const SizedBox(height: 32),

            // Verify Button
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.blueToTeal,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 12, offset: const Offset(0, 4),
                  )],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor:     Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Verify & Continue',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
                            fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Center(
              child: _resendTimer > 0
                  ? Text('Resend OTP in ${_resendTimer}s',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                        color: AppColors.textSecondaryLight))
                  : TextButton(
                      onPressed: () { setState(() => _resendTimer = 60); _startTimer(); },
                      child: const Text('Resend OTP',
                        style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
