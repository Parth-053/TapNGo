import '../models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

// ─── Auth Repository ──────────────────────────────────────────────────────────
class AuthRepository {
  final ApiClient _api;
  AuthRepository(this._api);

  Future<Map<String, dynamic>> firebaseLogin(String idToken, {String? fcmToken}) async {
    final res = await _api.post(ApiEndpoints.firebaseLogin, data: {
      'idToken': idToken,
      if (fcmToken != null) 'fcmToken': fcmToken,
    });
    return res['data'];
  }

  Future<Map<String, dynamic>> otpVerify(String idToken, String phone) async {
    final res = await _api.post(ApiEndpoints.otpVerify, data: {
      'idToken': idToken,
      'phone': phone,
    });
    return res['data'];
  }

  Future<UserModel> getMe() async {
    final res = await _api.get(ApiEndpoints.me);
    return UserModel.fromJson(res['data']);
  }

  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final res = await _api.put(ApiEndpoints.userProfile, data: data);
    return UserModel.fromJson(res['data']);
  }
}

// ─── Chat Repository ──────────────────────────────────────────────────────────
class ChatRepository {
  final ApiClient _api;
  ChatRepository(this._api);

  Future<({String sessionId, ChatMessage message})> sendMessage(
    String message, {String? sessionId}
  ) async {
    final res = await _api.post(ApiEndpoints.chatMessage, data: {
      'message': message,
      if (sessionId != null) 'sessionId': sessionId,
    });
    return (
      sessionId: res['data']['sessionId'] as String,
      message: ChatMessage.fromApiResponse(res['data']),
    );
  }

  Future<List<Map<String,dynamic>>> getSuggestions() async {
    final res = await _api.get(ApiEndpoints.chatSuggestions);
    return List<Map<String,dynamic>>.from(res['data']);
  }

  // Naya function: Drawer mein history dikhane ke liye
  Future<List<ChatSessionSummary>> getChatHistoryList() async {
    final res = await _api.get(ApiEndpoints.chatHistory);
    final list = res['data'] as List;
    return list.map((e) => ChatSessionSummary.fromJson(e)).toList();
  }

  // Naya function: Purani chat open karne ke liye
  Future<List<ChatMessage>> getSessionMessages(String sessionId) async {
    final res = await _api.get(ApiEndpoints.chatHistory, queryParams: {'sessionId': sessionId});
    final data = res['data'];
    if (data == null || data['messages'] == null) return [];
    final list = data['messages'] as List;
    return list.map((m) => ChatMessage.fromApiResponse(m)).toList(); 
  }
}

// ─── Bus Repository ───────────────────────────────────────────────────────────
class BusRepository {
  final ApiClient _api;
  BusRepository(this._api);

  Future<List<BusModel>> searchBuses({
    required String source, required String destination,
    required String travelDate, String? busType,
    double? maxFare, String? timePreference,
  }) async {
    final res = await _api.post(ApiEndpoints.busSearch, data: {
      'source': source, 'destination': destination, 'travelDate': travelDate,
      if (busType      != null) 'busType':        busType,
      if (maxFare      != null) 'maxFare':        maxFare,
      if (timePreference != null) 'timePreference': timePreference,
    });
    final list = res['data'] as List;
    return list.map((b) => BusModel.fromJson(b)).toList();
  }

  Future<SeatLayoutModel> getSeatLayout(String busId, String travelDate) async {
    final res = await _api.get(
      ApiEndpoints.seatLayout,
      queryParams: {'busId': busId, 'travelDate': travelDate},
    );
    return SeatLayoutModel.fromJson(res['data']);
  }

  Future<Map<String, dynamic>> holdSeats({
    required String busId,
    required List<String> seatNumbers,
    required String travelDate,
  }) async {
    final res = await _api.post(ApiEndpoints.seatHold, data: {
      'busId': busId, 'seatNumbers': seatNumbers, 'travelDate': travelDate,
    });
    return res['data'];
  }

  Future<void> releaseSeats(String holdToken) async {
    await _api.post(ApiEndpoints.seatRelease, data: {'holdToken': holdToken});
  }
}

// ─── Booking Repository ───────────────────────────────────────────────────────
class BookingRepository {
  final ApiClient _api;
  BookingRepository(this._api);

  Future<List<BookingModel>> getMyBookings() async {
    final res = await _api.get(ApiEndpoints.myBookings);
    final list = res['data']['items'] as List;
    return list.map((b) => BookingModel.fromJson(b)).toList();
  }

  Future<BookingModel> getBookingDetail(String bookingId) async {
    final res = await _api.get(ApiEndpoints.bookingDetail(bookingId));
    return BookingModel.fromJson(res['data']);
  }

  Future<BookingModel> cancelBooking(String bookingId, String reason) async {
    final res = await _api.put(
      ApiEndpoints.cancelBooking(bookingId),
      data: {'reason': reason},
    );
    return BookingModel.fromJson(res['data']);
  }
}

// ─── Payment Repository ───────────────────────────────────────────────────────
class PaymentRepository {
  final ApiClient _api;
  PaymentRepository(this._api);

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> bookingData) async {
    final res = await _api.post(ApiEndpoints.createOrder, data: {
      'bookingData': bookingData,
    });
    return res['data'];
  }

  Future<Map<String, dynamic>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final res = await _api.post(ApiEndpoints.verifyPayment, data: {
      'razorpayOrderId':  razorpayOrderId,
      'razorpayPaymentId':razorpayPaymentId,
      'razorpaySignature':razorpaySignature,
    });
    return res['data'];
  }
}