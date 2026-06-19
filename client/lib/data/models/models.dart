// ─── User Model ───────────────────────────────────────────────────────────────
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String role;
  final bool isNewUser;

  UserModel({
    required this.id, required this.name, required this.email,
    this.phone, this.photoUrl, required this.role, this.isNewUser = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id:        j['_id'] ?? '',
    name:      j['name'] ?? '',
    email:     j['email'] ?? '',
    phone:     j['phone'],
    photoUrl:  j['photoUrl'],
    role:      j['role'] ?? 'user',
    isNewUser: j['isNewUser'] ?? false,
  );
}

// ─── Bus Model ────────────────────────────────────────────────────────────────
class BusModel {
  final String busId;
  final String busName;
  final String busNumber;
  final String busType;
  final String operatorName;
  final String source;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final double fare;
  final int availableSeats;
  final int totalSeats;
  final double rating;
  final List<String> amenities;
  final List<BoardingPoint> boardingPoints;
  final List<BoardingPoint> droppingPoints;
  final String cancellationPolicy;
  final String providerName;

  BusModel({
    required this.busId, required this.busName, required this.busNumber,
    required this.busType, required this.operatorName, required this.source,
    required this.destination, required this.departureTime, required this.arrivalTime,
    required this.duration, required this.fare, required this.availableSeats,
    required this.totalSeats, required this.rating, required this.amenities,
    required this.boardingPoints, required this.droppingPoints,
    required this.cancellationPolicy, required this.providerName,
  });

  factory BusModel.fromJson(Map<String, dynamic> j) => BusModel(
    busId:              j['busId'] ?? j['providerId'] ?? '',
    busName:            j['busName'] ?? '',
    busNumber:          j['busNumber'] ?? '',
    busType:            j['busType'] ?? '',
    operatorName:       j['operatorName'] ?? '',
    source:             j['source'] ?? '',
    destination:        j['destination'] ?? '',
    departureTime:      j['departureTime'] ?? '',
    arrivalTime:        j['arrivalTime'] ?? '',
    duration:           j['duration'] ?? '',
    fare:               (j['fare'] ?? 0).toDouble(),
    availableSeats:     j['availableSeats'] ?? 0,
    totalSeats:         j['totalSeats'] ?? 0,
    rating:             (j['rating'] ?? 4.0).toDouble(),
    amenities:          List<String>.from(j['amenities'] ?? []),
    boardingPoints:     (j['boardingPoints'] as List? ?? [])
                          .map((e) => BoardingPoint.fromJson(e)).toList(),
    droppingPoints:     (j['droppingPoints'] as List? ?? [])
                          .map((e) => BoardingPoint.fromJson(e)).toList(),
    cancellationPolicy: j['cancellationPolicy'] ?? '',
    providerName:       j['providerName'] ?? '',
  );

  String get busTypeLabel {
    const labels = {
      'AC_SLEEPER': 'AC Sleeper', 'SLEEPER': 'Sleeper',
      'AC_SEATER': 'AC Seater', 'NON_AC_SEATER': 'Non-AC Seater',
      'VOLVO': 'Volvo', 'LUXURY': 'Luxury', 'SEMI_SLEEPER': 'Semi Sleeper',
    };
    return labels[busType] ?? busType;
  }
}

class BoardingPoint {
  final String name;
  final String time;
  final String address;
  BoardingPoint({required this.name, required this.time, required this.address});
  factory BoardingPoint.fromJson(Map<String, dynamic> j) =>
      BoardingPoint(name: j['name'] ?? '', time: j['time'] ?? '', address: j['address'] ?? '');
}

// ─── Seat Model ───────────────────────────────────────────────────────────────
class SeatModel {
  final String seatNumber;
  final int row;
  final int column;
  final String deck; // 'lower' | 'upper'
  final String type; // 'seater' | 'sleeper'
  final bool isLadies;
  String status; // 'available' | 'booked' | 'blocked' | 'selected'

  SeatModel({
    required this.seatNumber, required this.row, required this.column,
    required this.deck, required this.type,
    required this.isLadies, required this.status,
  });

  factory SeatModel.fromJson(Map<String, dynamic> j) => SeatModel(
    seatNumber: j['seatNumber'] ?? '',
    row:        j['row'] ?? 0,
    column:     j['column'] ?? 0,
    deck:       j['deck'] ?? 'lower',
    type:       j['type'] ?? 'seater',
    isLadies:   j['isLadies'] ?? false,
    status:     j['status'] ?? 'available',
  );

  bool get isAvailable => status == 'available';
  bool get isSelected  => status == 'selected';
  bool get isSleeper   => type == 'sleeper';
}

class SeatLayoutModel {
  final String busId;
  final int totalSeats;
  final int rows;
  final int columns;
  final bool upperDeck;
  final List<SeatModel> seats;

  SeatLayoutModel({
    required this.busId, required this.totalSeats, required this.rows,
    required this.columns, required this.upperDeck, required this.seats,
  });

  factory SeatLayoutModel.fromJson(Map<String, dynamic> j) => SeatLayoutModel(
    busId:      j['busId'] ?? '',
    totalSeats: j['totalSeats'] ?? 0,
    rows:       j['rows'] ?? 0,
    columns:    j['columns'] ?? 0,
    upperDeck:  j['upperDeck'] ?? false,
    seats:      (j['seats'] as List? ?? [])
                  .map((e) => SeatModel.fromJson(e)).toList(),
  );

  List<SeatModel> get lowerSeats => seats.where((s) => s.deck == 'lower').toList();
  List<SeatModel> get upperSeats => seats.where((s) => s.deck == 'upper').toList();
}

// ─── Chat Message Model ───────────────────────────────────────────────────────
class ChatMessage {
  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime timestamp;
  final String? action;
  final List<BusModel>? buses;
  final List<String>? quickReplies;
  final String? travelDate; // Carried from search results -> seat selection

  ChatMessage({
    required this.id, required this.role, required this.content,
    required this.timestamp, this.action, this.buses, this.quickReplies,
    this.travelDate,
  });

  bool get isUser      => role == 'user';
  bool get isAssistant => role == 'assistant';
  bool get hasBuses    => buses != null && buses!.isNotEmpty;

  factory ChatMessage.user(String content) => ChatMessage(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    role: 'user', content: content, timestamp: DateTime.now(),
  );

  factory ChatMessage.fromApiResponse(Map<String, dynamic> j) {
    final response = j['response'] ?? j;
    final data     = response['data'];
    List<BusModel>? buses;
    String? travelDate;
    if (data != null && data['buses'] != null) {
      buses = (data['buses'] as List).map((b) => BusModel.fromJson(b)).toList();
      travelDate = data['searchParams']?['travelDate'];
    }
    return ChatMessage(
      id:           DateTime.now().millisecondsSinceEpoch.toString(),
      role:         'assistant',
      content:      response['message'] ?? '',
      timestamp:    DateTime.now(),
      action:       response['action'],
      buses:        buses,
      quickReplies: List<String>.from(response['quickReplies'] ?? []),
      travelDate:   travelDate,
    );
  }

  // Stored history messages only carry {role, content, timestamp, metadata}.
  // Bus cards / quick replies are never persisted server-side, so a reloaded
  // past session shows the AI's text only — by design, not a bug.
  factory ChatMessage.fromHistoryJson(Map<String, dynamic> j) => ChatMessage(
    id:        '${j['timestamp']}_${j['role']}_${j['content'].hashCode}',
    role:      j['role'] ?? 'assistant',
    content:   j['content'] ?? '',
    timestamp: DateTime.tryParse(j['timestamp']?.toString() ?? '') ?? DateTime.now(),
    action:    j['metadata']?['action'],
  );
}

// ─── Chat Session Summary (for Drawer history list) ──────────────────────────
class ChatSessionSummary {
  final String sessionId;
  final String title;
  final DateTime lastMessageAt;

  ChatSessionSummary({
    required this.sessionId, required this.title, required this.lastMessageAt,
  });

  factory ChatSessionSummary.fromJson(Map<String, dynamic> j) {
    final messages = (j['messages'] as List?) ?? [];
    String title = 'New Chat';
    for (final m in messages) {
      if (m['role'] == 'user') {
        final text = (m['content'] ?? '').toString().trim();
        if (text.isNotEmpty) {
          title = text.length > 42 ? '${text.substring(0, 42)}…' : text;
          break;
        }
      }
    }
    return ChatSessionSummary(
      sessionId:     j['sessionId'] ?? '',
      title:         title,
      lastMessageAt: DateTime.tryParse(j['lastMessageAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

// ─── Booking Model ────────────────────────────────────────────────────────────
class BookingModel {
  final String bookingId;
  final String busName;
  final String busType;
  final String operatorName;
  final BookingRoute route;
  final List<PassengerModel> passengers;
  final BookingPayment payment;
  final String status;
  final String? ticketUrl;
  final String? qrCode;
  final double refundAmount;
  final DateTime createdAt;

  BookingModel({
    required this.bookingId, required this.busName, required this.busType,
    required this.operatorName, required this.route, required this.passengers,
    required this.payment, required this.status, this.ticketUrl, this.qrCode,
    this.refundAmount = 0, required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> j) => BookingModel(
    bookingId:    j['bookingId'] ?? '',
    busName:      j['busName'] ?? '',
    busType:      j['busType'] ?? '',
    operatorName: j['operatorName'] ?? '',
    route:        BookingRoute.fromJson(j['route'] ?? {}),
    passengers:   (j['passengers'] as List? ?? [])
                    .map((p) => PassengerModel.fromJson(p)).toList(),
    payment:      BookingPayment.fromJson(j['payment'] ?? {}),
    status:       j['status'] ?? 'pending',
    ticketUrl:    j['ticketUrl'],
    qrCode:       j['qrCode'],
    refundAmount: (j['refundAmount'] ?? 0).toDouble(),
    createdAt:    DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
  );

  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';
}

class BookingRoute {
  final String source;
  final String destination;
  final DateTime travelDate;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final String boardingPoint;
  final String droppingPoint;

  BookingRoute({
    required this.source, required this.destination, required this.travelDate,
    required this.departureTime, required this.arrivalTime, required this.duration,
    required this.boardingPoint, required this.droppingPoint,
  });

  factory BookingRoute.fromJson(Map<String, dynamic> j) => BookingRoute(
    source:        j['source'] ?? '',
    destination:   j['destination'] ?? '',
    travelDate:    DateTime.tryParse(j['travelDate'] ?? '') ?? DateTime.now(),
    departureTime: j['departureTime'] ?? '',
    arrivalTime:   j['arrivalTime'] ?? '',
    duration:      j['duration'] ?? '',
    boardingPoint: j['boardingPoint'] ?? '',
    droppingPoint: j['droppingPoint'] ?? '',
  );
}

class BookingPayment {
  final double providerFare;
  final double platformFee;
  final double totalAmount;
  final String paymentStatus;

  BookingPayment({
    required this.providerFare, required this.platformFee,
    required this.totalAmount, required this.paymentStatus,
  });

  factory BookingPayment.fromJson(Map<String, dynamic> j) => BookingPayment(
    providerFare:  (j['providerFare']  ?? 0).toDouble(),
    platformFee:   (j['platformFee']   ?? 0).toDouble(),
    totalAmount:   (j['totalAmount']   ?? 0).toDouble(),
    paymentStatus: j['paymentStatus']  ?? 'pending',
  );
}

class PassengerModel {
  final String name;
  final int age;
  final String gender;
  final String seatNumber;
  final String deck;

  PassengerModel({
    required this.name, required this.age, required this.gender,
    required this.seatNumber, required this.deck,
  });

  factory PassengerModel.fromJson(Map<String, dynamic> j) => PassengerModel(
    name:       j['name'] ?? '',
    age:        j['age'] ?? 0,
    gender:     j['gender'] ?? 'M',
    seatNumber: j['seatNumber'] ?? '',
    deck:       j['deck'] ?? 'lower',
  );

  Map<String, dynamic> toJson() => {
    'name': name, 'age': age, 'gender': gender,
    'seatNumber': seatNumber, 'deck': deck,
    'seatType': deck == 'upper' || deck == 'lower' ? 'sleeper' : 'seater',
  };
}