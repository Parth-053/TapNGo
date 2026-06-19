import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/providers.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> bookingData;
  const PaymentScreen({super.key, required this.bookingData});
  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  late Razorpay _razorpay;
  bool _isProcessing = false;
  String _statusText = '';

  double get _providerFare => (widget.bookingData['providerFare'] as num).toDouble();
  double get _platformFee => 10;
  double get _totalAmount => _providerFare + _platformFee;

  Map get _route => widget.bookingData['route'] as Map;
  List get _passengers => widget.bookingData['passengers'] as List;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _startPayment() async {
    setState(() { _isProcessing = true; _statusText = 'Creating secure order...'; });
    try {
      final order = await ref.read(paymentRepositoryProvider).createOrder(widget.bookingData);

      setState(() => _statusText = 'Opening Razorpay...');

      final options = {
        'key':         order['keyId'],
        'amount':      order['amountInPaise'],
        'currency':    'INR',
        'name':        'TapNGo',
        'description': '${_route['source']} → ${_route['destination']}',
        'order_id':    order['orderId'],
        'prefill': {
          'contact': widget.bookingData['contactPhone'],
          'email':   widget.bookingData['contactEmail'],
        },
        'theme': {'color': '#1565C0'},
      };
      _razorpay.open(options);
    } catch (e) {
      setState(() => _isProcessing = false);
      _showError('Failed to start payment. Please try again.');
    }
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    setState(() => _statusText = 'Verifying payment...');
    try {
      final result = await ref.read(paymentRepositoryProvider).verifyPayment(
        razorpayOrderId:   response.orderId!,
        razorpayPaymentId: response.paymentId!,
        razorpaySignature: response.signature!,
      );

      ref.read(busProvider.notifier).clearSelection();
      ref.read(bookingsProvider.notifier).loadBookings();

      if (mounted) {
        context.go(AppRoutes.bookingConfirmation, extra: result['bookingId'] as String);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showError('Payment succeeded but confirmation failed. Contact support with your payment ID.');
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    setState(() => _isProcessing = false);
    _showError(response.message?.isNotEmpty == true
        ? response.message!
        : 'Payment was cancelled or failed');
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    setState(() => _isProcessing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${response.walletName}...')),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  Future<void> _onBack() async {
    final token = ref.read(busProvider).holdToken;
    if (token != null) {
      await ref.read(busRepositoryProvider).releaseSeats(token);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Payment',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _isProcessing ? null : _onBack,
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _journeyCard(),
              const SizedBox(height: 14),
              _passengersCard(),
              const SizedBox(height: 14),
              _fareCard(),
              const SizedBox(height: 14),
              _securityNote(),
              const SizedBox(height: 100),
            ],
          ),

          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppColors.primaryBlue),
                      const SizedBox(height: 16),
                      Text(_statusText, style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 13, color: AppColors.textPrimaryLight)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _journeyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('${_route['source']} → ${_route['destination']}',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 17,
                    fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              Text(widget.bookingData['busType'] ?? '',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                  color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),
          Text(widget.bookingData['busName'] ?? '',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: Colors.white.withOpacity(0.85))),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 13, color: Colors.white70),
              const SizedBox(width: 6),
              Text(
                _route['travelDate'] != null
                    ? DateFormat('dd MMM yyyy, EEE').format(DateTime.parse(_route['travelDate']))
                    : '',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.white),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.access_time_rounded, size: 13, color: Colors.white70),
              const SizedBox(width: 6),
              Text(_route['departureTime'] ?? '',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _passengersCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_passengers.length} Passenger${_passengers.length > 1 ? "s" : ""}',
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
              fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
          const SizedBox(height: 10),
          ..._passengers.map((p) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(p['seatNumber'],
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                      fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(p['name'],
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                    color: AppColors.textPrimaryLight))),
                Text('${p['age']} • ${p['gender'] == 'M' ? 'Male' : p['gender'] == 'F' ? 'Female' : 'Other'}',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5,
                    color: AppColors.textSecondaryLight)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _fareCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          _fareRow('Bus Fare (${_passengers.length} seat${_passengers.length > 1 ? "s" : ""})', _providerFare),
          const SizedBox(height: 10),
          _fareRow('Platform Fee', _platformFee),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          _fareRow('Total Amount', _totalAmount, isTotal: true),
        ],
      ),
    );
  }

  Widget _fareRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(
          fontFamily: 'Poppins', fontSize: isTotal ? 14 : 13,
          fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
          color: isTotal ? AppColors.textPrimaryLight : AppColors.textSecondaryLight,
        )),
        Text('₹${amount.toStringAsFixed(0)}', style: TextStyle(
          fontFamily: 'Poppins', fontSize: isTotal ? 18 : 13,
          fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          color: isTotal ? AppColors.primaryNavy : AppColors.textPrimaryLight,
        )),
      ],
    );
  }

  Widget _securityNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.successLight, borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, size: 16, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Payments are secured by Razorpay with bank-grade encryption',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.success.withOpacity(0.9))),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: AppColors.primaryNavy.withOpacity(0.08),
          blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.blueToTeal,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3),
                blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _startPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text('Pay ₹${_totalAmount.toStringAsFixed(0)} Now',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
                  fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}