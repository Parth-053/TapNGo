import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});
  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  BookingModel? _booking;
  bool _isLoading = true;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final booking = await ref.read(bookingRepositoryProvider).getBookingDetail(widget.bookingId);
      if (!mounted) return; // Added safety check
      setState(() { _booking = booking; _isLoading = false; });
    } catch (_) {
      if (!mounted) return; // Added safety check
      setState(() => _isLoading = false);
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _openTicket() async {
    if (_booking?.ticketUrl == null) return;
    final root = AppStrings.apiBaseUrl.replaceAll('/api/v1', '');
    final url = Uri.parse('$root${_booking!.ticketUrl}');
    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _showCancelDialog() async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Booking?',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Refund amount depends on how close you are to the travel date.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5, color: AppColors.textSecondaryLight)),
            const SizedBox(height: 14),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(hintText: 'Reason for cancellation'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Booking', style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondaryLight))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Cancel', style: TextStyle(fontFamily: 'Poppins',
              color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isCancelling = true);
      try {
        await ref.read(bookingsProvider.notifier).cancelBooking(
          widget.bookingId,
          reasonCtrl.text.trim().isEmpty ? 'User requested cancellation' : reasonCtrl.text.trim(),
        );
        await _load();
      } catch (e) {
        // FIX: Changed !context.mounted to !mounted specifically for State classes
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to cancel booking'), backgroundColor: AppColors.error),
        );
      } finally {
        if (mounted) setState(() => _isCancelling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _goBack),
        title: const Text('Booking Details',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _booking == null
              ? const Center(child: Text('Booking not found', style: TextStyle(fontFamily: 'Poppins')))
              : _detailView(_booking!),
    );
  }

  Widget _detailView(BookingModel b) {
    final canCancel = b.status == 'confirmed' && b.route.travelDate.isAfter(DateTime.now());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _statusBanner(b),
        const SizedBox(height: 14),
        _routeCard(b),
        const SizedBox(height: 14),
        _passengersCard(b),
        const SizedBox(height: 14),
        _pointsCard(b),
        const SizedBox(height: 14),
        _fareCard(b),

        if (b.qrCode != null) ...[
          const SizedBox(height: 14),
          _qrCard(b),
        ],

        if (b.status == 'cancelled') ...[
          const SizedBox(height: 14),
          _refundCard(b),
        ],

        const SizedBox(height: 20),

        if (b.ticketUrl != null)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _openTicket,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download Ticket PDF'),
            ),
          ),

        if (canCancel) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _isCancelling ? null : _showCancelDialog,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              child: _isCancelling
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.error))
                  : const Text('Cancel Booking'),
            ),
          ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _statusBanner(BookingModel b) {
    final (label, color, icon) = switch (b.status) {
      'confirmed' => ('Confirmed', AppColors.success, Icons.check_circle_rounded),
      'cancelled' => ('Cancelled', AppColors.error, Icons.cancel_rounded),
      'completed' => ('Trip Completed', AppColors.info, Icons.flag_circle_rounded),
      _ => ('Pending', AppColors.warning, Icons.hourglass_top_rounded),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                  fontWeight: FontWeight.w700, color: color)),
                Text(b.bookingId, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                  color: AppColors.textSecondaryLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _routeCard(BookingModel b) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.route.source, style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text(b.route.departureTime, style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
                ],
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white70),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(b.route.destination, style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text(b.route.arrivalTime, style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 13, color: Colors.white70),
              const SizedBox(width: 6),
              Text(DateFormat('dd MMM yyyy, EEEE').format(b.route.travelDate),
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.directions_bus_rounded, size: 13, color: Colors.white70),
              const SizedBox(width: 6),
              Text('${b.busName} • ${b.busType.replaceAll('_', ' ')}',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _passengersCard(BookingModel b) {
    return _card(
      title: 'Passengers (${b.passengers.length})',
      child: Column(
        children: b.passengers.map((p) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
                      fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
                    Text('${p.age} yrs • ${p.gender == "M" ? "Male" : p.gender == "F" ? "Female" : "Other"}',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5, color: AppColors.textSecondaryLight)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(gradient: AppColors.blueToTeal, borderRadius: BorderRadius.circular(8)),
                child: Text('${p.seatNumber} • ${p.deck == "upper" ? "Upper" : "Lower"}',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                    fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _pointsCard(BookingModel b) {
    return _card(
      title: 'Boarding & Dropping',
      child: Column(
        children: [
          Row(children: [
            const Icon(Icons.trip_origin_rounded, color: AppColors.primaryTeal, size: 16),
            const SizedBox(width: 10),
            Expanded(child: Text(b.route.boardingPoint, style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 13, color: AppColors.textPrimaryLight))),
          ]),
          const Padding(
            padding: EdgeInsets.only(left: 7, top: 4, bottom: 4),
            child: SizedBox(height: 16, child: VerticalDivider(width: 1, thickness: 1.5)),
          ),
          Row(children: [
            const Icon(Icons.location_on_rounded, color: AppColors.error, size: 16),
            const SizedBox(width: 10),
            Expanded(child: Text(b.route.droppingPoint, style: const TextStyle(
              fontFamily: 'Poppins', fontSize: 13, color: AppColors.textPrimaryLight))),
          ]),
        ],
      ),
    );
  }

  Widget _fareCard(BookingModel b) {
    return _card(
      title: 'Fare Details',
      child: Column(
        children: [
          _row('Bus Fare', '₹${b.payment.providerFare.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          _row('Platform Fee', '₹${b.payment.platformFee.toStringAsFixed(0)}'),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
          _row('Total Paid', '₹${b.payment.totalAmount.toStringAsFixed(0)}', isBold: true),
        ],
      ),
    );
  }

  Widget _qrCard(BookingModel b) {
    Uint8List? bytes;
    try {
      final base64Str = b.qrCode!.split(',').last;
      bytes = base64Decode(base64Str);
    } catch (_) {}

    return _card(
      title: 'Scan at Boarding',
      child: Center(
        child: bytes != null
            ? Image.memory(bytes, width: 140, height: 140)
            : const SizedBox(height: 140, child: Center(child: Icon(Icons.qr_code_2_rounded, size: 80, color: AppColors.textHintLight))),
      ),
    );
  }

  Widget _refundCard(BookingModel b) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: b.refundAmount > 0 ? AppColors.successLight : AppColors.errorLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(b.refundAmount > 0 ? Icons.currency_rupee_rounded : Icons.block_rounded,
            color: b.refundAmount > 0 ? AppColors.success : AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              b.refundAmount > 0
                  ? 'Refund of ₹${b.refundAmount.toStringAsFixed(0)} will be processed in 5-7 business days'
                  : 'No refund applicable as per cancellation policy',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
                color: b.refundAmount > 0 ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
            fontWeight: FontWeight.w700, color: AppColors.textSecondaryLight, letterSpacing: 0.3)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontFamily: 'Poppins',
          fontSize: isBold ? 14 : 13, fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
          color: isBold ? AppColors.textPrimaryLight : AppColors.textSecondaryLight)),
        Text(value, style: TextStyle(fontFamily: 'Poppins',
          fontSize: isBold ? 17 : 13, fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
          color: isBold ? AppColors.primaryNavy : AppColors.textPrimaryLight)),
      ],
    );
  }
}