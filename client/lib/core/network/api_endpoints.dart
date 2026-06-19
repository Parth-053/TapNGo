class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth ──────────────────────────────────────────────────────────────
  static const String firebaseLogin  = '/auth/firebase-login';
  static const String otpVerify      = '/auth/otp-verify';
  static const String refreshToken   = '/auth/refresh-token';
  static const String me             = '/auth/me';

  // ── Users ─────────────────────────────────────────────────────────────
  static const String userProfile    = '/users/profile';

  // ── Chat ──────────────────────────────────────────────────────────────
  static const String chatMessage    = '/chat/message';
  static const String chatHistory    = '/chat/history';
  static const String chatSuggestions= '/chat/suggestions';

  // ── Buses ─────────────────────────────────────────────────────────────
  static const String busSearch      = '/buses/search';
  static String busSeats(String id)   => '/buses/$id/seats';

  // ── Seats ─────────────────────────────────────────────────────────────
  static const String seatLayout     = '/seats/layout';
  static const String seatHold       = '/seats/hold';
  static const String seatRelease    = '/seats/release';

  // ── Bookings ──────────────────────────────────────────────────────────
  static const String myBookings         = '/bookings/my';
  static String bookingDetail(String id) => '/bookings/$id';
  static String cancelBooking(String id) => '/bookings/$id/cancel';

  // ── Payments ──────────────────────────────────────────────────────────
  static const String createOrder    = '/payments/create-order';
  static const String verifyPayment  = '/payments/verify';
}