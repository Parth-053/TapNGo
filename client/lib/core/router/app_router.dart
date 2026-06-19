import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/otp_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/chat/chat_screen.dart';
import '../../presentation/screens/bus_search/bus_results_screen.dart';
import '../../presentation/screens/seat_selection/seat_selection_screen.dart';
import '../../presentation/screens/passenger_details/passenger_details_screen.dart';
import '../../presentation/screens/payment/payment_screen.dart';
import '../../presentation/screens/booking_confirmation/booking_confirmation_screen.dart';
import '../../presentation/screens/bookings/my_bookings_screen.dart';
import '../../presentation/screens/bookings/booking_detail_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/providers/providers.dart';
import '../../data/models/models.dart';

class AppRoutes {
  static const String splash              = '/';
  static const String onboarding          = '/onboarding';
  static const String login               = '/login';
  static const String otp                 = '/otp';
  static const String home                = '/home';
  static const String chat                = '/chat';
  static const String busResults          = '/bus-results';
  static const String seatSelection       = '/seat-selection';
  static const String passengerDetails    = '/passenger-details';
  static const String payment             = '/payment';
  static const String bookingConfirmation = '/booking-confirmation';
  static const String myBookings          = '/my-bookings';
  static const String bookingDetail       = '/booking-detail';
  static const String profile             = '/profile';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isLoggedIn  = authState.isLoggedIn;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
                          state.matchedLocation == AppRoutes.otp  ||
                          state.matchedLocation == AppRoutes.onboarding ||
                          state.matchedLocation == AppRoutes.splash;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && (state.matchedLocation == AppRoutes.login ||
                          state.matchedLocation == AppRoutes.otp)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash,    builder: (c, s) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding,builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login,     builder: (c, s) => const LoginScreen()),
      
      // FIX: Updated OTP route to accept Map containing phone and verificationId
      GoRoute(
        path: AppRoutes.otp,       
        builder: (c, s) {
          final args = s.extra as Map<String, dynamic>;
          return OtpScreen(
            phone: args['phone'] as String,
            verificationId: args['verificationId'] as String,
          );
        },
      ),
      
      GoRoute(path: AppRoutes.home,      builder: (c, s) => const HomeScreen()),
      GoRoute(path: AppRoutes.chat,      builder: (c, s) => const ChatScreen()),
      GoRoute(
        path: AppRoutes.busResults,
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>;
          return BusResultsScreen(
            buses:      extra['buses'] as List<BusModel>,
            travelDate: extra['travelDate'] as String,
          );
        },
      ),
      GoRoute(path: AppRoutes.seatSelection,    builder: (c, s) => const SeatSelectionScreen()),
      GoRoute(path: AppRoutes.passengerDetails, builder: (c, s) => const PassengerDetailsScreen()),
      GoRoute(
        path: AppRoutes.payment,
        builder: (c, s) => PaymentScreen(bookingData: s.extra as Map<String, dynamic>),
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmation,
        builder: (c, s) => BookingConfirmationScreen(bookingId: s.extra as String),
      ),
      GoRoute(path: AppRoutes.myBookings,  builder: (c, s) => const MyBookingsScreen()),
      GoRoute(
        path: AppRoutes.bookingDetail,
        builder: (c, s) => BookingDetailScreen(bookingId: s.extra as String),
      ),
      GoRoute(path: AppRoutes.profile, builder: (c, s) => const ProfileScreen()),
    ],
  );
});