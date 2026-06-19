import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppStrings {
  AppStrings._();

  static const String appName       = 'TapNGo';
  static const String appTagline    = 'Your AI Booking Companion';
  
  // ── Environment Variables ────────────────────────────────────────────────
  static String get apiBaseUrl  => dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:3000/api/v1';
  static String get razorpayKey => dotenv.env['RAZORPAY_KEY_ID'] ?? '';

  // Onboarding
  static const List<Map<String, String>> onboardingData = [
    {
      'title': 'Just Say It, We Book It',
      'subtitle': 'Type or speak your destination — our AI handles everything from search to ticket.',
      'animation': 'assets/animations/ai_chat.json',
    },
    {
      'title': 'Best Buses, Best Prices',
      'subtitle': 'AI compares hundreds of buses and picks the perfect one for your journey.',
      'animation': 'assets/animations/bus_search.json',
    },
    {
      'title': 'Safe & Instant Booking',
      'subtitle': 'Secure payments via Razorpay. Get ticket PDF on your phone instantly.',
      'animation': 'assets/animations/ticket.json',
    },
  ];

  // Auth
  static const String loginTitle       = 'Welcome to TapNGo';
  static const String loginSubtitle    = 'Sign in to start your smart journey';
  static const String continueGoogle   = 'Continue with Google';
  static const String continuePhone    = 'Continue with Phone';
  static const String orDivider        = '— OR —';
  static const String enterPhone       = 'Enter your mobile number';
  static const String enterOtp         = 'Enter OTP';
  static const String otpSent          = 'OTP sent to ';
  static const String verify           = 'Verify';
  static const String resendOtp        = 'Resend OTP';

  // Chat
  static const String chatHint         = 'Where do you want to go?';
  static const String chatGreeting     = 'Namaste!  I\'m your AI travel assistant. Just tell me where you want to go and I\'ll handle the rest!';
  static const String voiceHint        = 'Tap to speak...';
  static const String listening        = 'Listening...';

  // Booking
  static const String selectSeat       = 'Select Your Seat';
  static const String passengerDetails = 'Passenger Details';
  static const String proceedPayment   = 'Proceed to Payment';
  static const String bookingConfirmed = 'Booking Confirmed! 🎉';
  static const String myBookings       = 'My Bookings';

  // Errors
  static const String somethingWrong   = 'Something went wrong. Please try again.';
  static const String noInternet       = 'No internet connection';
  static const String sessionExpired   = 'Session expired. Please login again.';
}
