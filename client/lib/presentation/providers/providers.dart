import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/local_storage.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';

// ── Infra Providers ────────────────────────────────────────────────────────
final localStorageProvider = Provider<LocalStorage>((ref) => LocalStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.read(localStorageProvider);
  return ApiClient(storage);
});

// ── Repositories ───────────────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>(
    (ref) => AuthRepository(ref.read(apiClientProvider)));

final chatRepositoryProvider = Provider<ChatRepository>(
    (ref) => ChatRepository(ref.read(apiClientProvider)));

final chatHistoryListProvider = FutureProvider.autoDispose<List<ChatSessionSummary>>((ref) {
  return ref.read(chatRepositoryProvider).getChatHistoryList();
});

final busRepositoryProvider = Provider<BusRepository>(
    (ref) => BusRepository(ref.read(apiClientProvider)));

final bookingRepositoryProvider = Provider<BookingRepository>(
    (ref) => BookingRepository(ref.read(apiClientProvider)));

final paymentRepositoryProvider = Provider<PaymentRepository>(
    (ref) => PaymentRepository(ref.read(apiClientProvider)));

// ── Theme Provider ─────────────────────────────────────────────────────────
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.read(localStorageProvider));
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final LocalStorage _storage;
  ThemeModeNotifier(this._storage) : super(ThemeMode.system) {
    _load();
  }
  Future<void> _load() async {
    final saved = await _storage.getThemeMode();
    state = saved == 'dark' ? ThemeMode.dark
          : saved == 'light' ? ThemeMode.light
          : ThemeMode.system;
  }
  Future<void> toggle() async {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _storage.setThemeMode(state == ThemeMode.dark ? 'dark' : 'light');
  }
}

// ── Auth Provider ──────────────────────────────────────────────────────────
class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;
  final bool isLoggedIn;

  const AuthState({
    this.isLoading = false, this.user, this.error, this.isLoggedIn = false,
  });

  AuthState copyWith({bool? isLoading, UserModel? user, String? error, bool? isLoggedIn}) =>
      AuthState(
        isLoading:  isLoading  ?? this.isLoading,
        user:       user       ?? this.user,
        error:      error,
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      );
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider), ref.read(localStorageProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final LocalStorage   _storage;
  final _googleSignIn  = GoogleSignIn();

  AuthNotifier(this._repo, this._storage) : super(const AuthState()) {
    checkLogin();
  }

  Future<void> checkLogin() async {
    final loggedIn = await _storage.isLoggedIn();
    if (loggedIn) {
      try {
        final user = await _repo.getMe();
        state = AuthState(isLoggedIn: true, user: user);
      } catch (_) {
        await _storage.clearAll();
        state = const AuthState(isLoggedIn: false);
      }
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final gUser = await _googleSignIn.signIn();
      if (gUser == null) { state = state.copyWith(isLoading: false); return false; }

      final gAuth   = await gUser.authentication;
      final cred    = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken, idToken: gAuth.idToken,
      );
      final fbUser  = await FirebaseAuth.instance.signInWithCredential(cred);
      final idToken = await fbUser.user!.getIdToken();

      final data = await _repo.firebaseLogin(idToken!);
      await _saveSession(data);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // FIX: OTP validation accepts phone number correctly
  Future<bool> verifyOtp(String firebaseIdToken, String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.otpVerify(firebaseIdToken, phone);
      await _saveSession(data);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    await _storage.saveAccessToken(data['accessToken']);
    await _storage.saveRefreshToken(data['refreshToken']);
    final user = UserModel.fromJson(data['user']);
    await _storage.saveUserId(user.id);
    state = AuthState(isLoggedIn: true, user: user);
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
    await _storage.clearAll();
    state = const AuthState(isLoggedIn: false);
  }
}

// ── Chat Provider ──────────────────────────────────────────────────────────
class ChatState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final bool isLoadingSession;
  final String? sessionId;
  final String? error;
  final List<Map<String, dynamic>> suggestions;

  const ChatState({
    this.messages = const [], this.isTyping = false, this.isLoadingSession = false,
    this.sessionId, this.error, this.suggestions = const [],
  });

  ChatState copyWith({
    List<ChatMessage>? messages, bool? isTyping, bool? isLoadingSession,
    String? sessionId, String? error, List<Map<String, dynamic>>? suggestions,
  }) => ChatState(
    messages:         messages         ?? this.messages,
    isTyping:         isTyping         ?? this.isTyping,
    isLoadingSession: isLoadingSession ?? this.isLoadingSession,
    sessionId:        sessionId        ?? this.sessionId,
    error:            error,
    suggestions:      suggestions      ?? this.suggestions,
  );
}

// FIX: Removed extra 'ref' parameter to solve the positional argument error
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.read(chatRepositoryProvider)); 
});

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repo;
  
  // FIX: Removed the extra argument requirement
  ChatNotifier(this._repo) : super(const ChatState()) { 
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    try {
      final s = await _repo.getSuggestions();
      state = state.copyWith(suggestions: s);
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    final userMsg = ChatMessage.user(text);
    
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isTyping: true, error: null,
    );

    try {
      final result = await _repo.sendMessage(
        text, sessionId: state.sessionId, // history hat gaya hai
      );
      state = state.copyWith(
        messages:  [...state.messages, result.message],
        isTyping:  false,
        sessionId: result.sessionId,
      );
    } catch (e) {
      state = state.copyWith(isTyping: false, error: e.toString());
    }
  }

  Future<void> loadSession(String sessionId) async {
    state = ChatState(isLoadingSession: true, suggestions: state.suggestions);
    try {
      final messages = await _repo.getSessionMessages(sessionId);
      state = ChatState(
        messages: messages, sessionId: sessionId, suggestions: state.suggestions,
      );
    } catch (e) {
      state = ChatState(
        suggestions: state.suggestions,
        error: 'Could not load this conversation',
      );
    }
  }

  void clearChat() => state = ChatState(suggestions: state.suggestions);
}

// ── Bus Provider ───────────────────────────────────────────────────────────
class BusSearchState {
  final bool isLoading;
  final List<BusModel> buses;
  final String? error;
  final BusModel? selectedBus;
  final String? travelDate;
  final SeatLayoutModel? seatLayout;
  final List<SeatModel> selectedSeats;
  final String? holdToken;

  const BusSearchState({
    this.isLoading = false, this.buses = const [], this.error,
    this.selectedBus, this.travelDate, this.seatLayout,
    this.selectedSeats = const [], this.holdToken,
  });

  BusSearchState copyWith({
    bool? isLoading, List<BusModel>? buses, String? error,
    BusModel? selectedBus, String? travelDate, SeatLayoutModel? seatLayout,
    List<SeatModel>? selectedSeats, String? holdToken,
  }) => BusSearchState(
    isLoading:     isLoading     ?? this.isLoading,
    buses:         buses         ?? this.buses,
    error:         error,
    selectedBus:   selectedBus   ?? this.selectedBus,
    travelDate:    travelDate    ?? this.travelDate,
    seatLayout:    seatLayout    ?? this.seatLayout,
    selectedSeats: selectedSeats ?? this.selectedSeats,
    holdToken:     holdToken     ?? this.holdToken,
  );

  double get totalFare => selectedBus == null
      ? 0
      : selectedBus!.fare * (selectedSeats.isEmpty ? 1 : selectedSeats.length);
}

final busProvider = StateNotifierProvider<BusNotifier, BusSearchState>((ref) {
  return BusNotifier(ref.read(busRepositoryProvider));
});

class BusNotifier extends StateNotifier<BusSearchState> {
  final BusRepository _repo;
  BusNotifier(this._repo) : super(const BusSearchState());

  Future<void> searchBuses({
    required String source, required String destination,
    required String travelDate, String? busType, double? maxFare,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final buses = await _repo.searchBuses(
        source: source, destination: destination, travelDate: travelDate,
        busType: busType, maxFare: maxFare,
      );
      state = state.copyWith(isLoading: false, buses: buses);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadSeatLayout(String busId, String travelDate) async {
    state = state.copyWith(isLoading: true, travelDate: travelDate);
    try {
      final layout = await _repo.getSeatLayout(busId, travelDate);
      state = state.copyWith(isLoading: false, seatLayout: layout);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void selectBus(BusModel bus, {String? travelDate}) =>
      state = state.copyWith(selectedBus: bus, travelDate: travelDate);

  void toggleSeat(SeatModel seat) {
    if (!seat.isAvailable && !seat.isSelected) return;
    final list = List<SeatModel>.from(state.selectedSeats);
    if (seat.isSelected) {
      seat.status = 'available';
      list.removeWhere((s) => s.seatNumber == seat.seatNumber);
    } else {
      if (list.length >= 6) return; // Max 6 seats
      seat.status = 'selected';
      list.add(seat);
    }
    state = state.copyWith(selectedSeats: list);
  }

  Future<String?> holdSeats([String? travelDateOverride]) async {
    final bus = state.selectedBus;
    final travelDate = travelDateOverride ?? state.travelDate;
    if (bus == null || state.selectedSeats.isEmpty || travelDate == null) return null;
    try {
      final res = await _repo.holdSeats(
        busId:       bus.busId,
        seatNumbers: state.selectedSeats.map((s) => s.seatNumber).toList(),
        travelDate:  travelDate,
      );
      state = state.copyWith(holdToken: res['holdToken']);
      return res['holdToken'];
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  void clearSelection() => state = const BusSearchState();
}

// ── Booking Provider ───────────────────────────────────────────────────────
final bookingsProvider = StateNotifierProvider<BookingsNotifier, AsyncValue<List<BookingModel>>>((ref) {
  return BookingsNotifier(ref.read(bookingRepositoryProvider));
});

class BookingsNotifier extends StateNotifier<AsyncValue<List<BookingModel>>> {
  final BookingRepository _repo;
  BookingsNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadBookings();
  }

  Future<void> loadBookings() async {
    state = const AsyncValue.loading();
    try {
      final bookings = await _repo.getMyBookings();
      state = AsyncValue.data(bookings);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> cancelBooking(String bookingId, String reason) async {
    await _repo.cancelBooking(bookingId, reason);
    loadBookings();
  }
}