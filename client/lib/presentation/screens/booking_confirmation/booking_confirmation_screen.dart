import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class BookingConfirmationScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const BookingConfirmationScreen({super.key, required this.bookingId});
  @override
  ConsumerState<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends ConsumerState<BookingConfirmationScreen> {
  BookingModel? _booking;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final booking = await ref.read(bookingRepositoryProvider).getBookingDetail(widget.bookingId);
      setState(() { _booking = booking; _isLoading = false; });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openTicket() async {
    if (_booking?.ticketUrl == null) return;
    final root = AppStrings.apiBaseUrl.replaceAll('/api/v1', '');
    final url = Uri.parse('$root${_booking!.ticketUrl}');
    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _booking == null
                  ? _errorState()
                  : _confirmedState(_booking!),
        ),
        bottomNavigationBar: (_isLoading || _booking == null) ? null : _buildBottomBar(),
      ),
    );
  }

  Widget _buildBottomBar() {
    final b = _booking!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: AppColors.primaryNavy.withValues(alpha: 0.08),
          blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.go(AppRoutes.bookingDetail, extra: b.bookingId),
                child: const Text('View Details'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.blueToTeal, borderRadius: BorderRadius.circular(14)),
                child: ElevatedButton(
                  onPressed: () => context.go(AppRoutes.home),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Done', style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 56, color: AppColors.error),
            const SizedBox(height: 16),
            const Text('Could not load booking details',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.myBookings),
              child: const Text('Go to My Bookings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmedState(BookingModel b) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Success Icon
          Container(
            width: 96, height: 96,
            decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 56, color: AppColors.success),
          ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),

          const SizedBox(height: 24),

          const Text('Booking Confirmed! 🎉',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 22,
              fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 6),

          Text(b.bookingId,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
              color: AppColors.textSecondaryLight, fontWeight: FontWeight.w600),
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 28),

          // Ticket Card
          _ticketCard(b).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: 20),

          // Ticket status
          if (b.ticketUrl == null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: AppColors.infoLight, borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.info)),
                  const SizedBox(width: 10),
                  const Text('Generating your ticket PDF...',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.info)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _load,
                    child: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.info),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openTicket,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download Ticket PDF'),
              ),
            ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _ticketCard(BookingModel b) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primaryNavy.withValues(alpha: 0.08),
          blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Column(
        children: [
          // Header gradient
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.route.source, style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text(b.route.departureTime, style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
                Column(
                  children: [
                    const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 18),
                    Text(b.route.duration, style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 10, color: Colors.white.withValues(alpha: 0.75))),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(b.route.destination, style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text(b.route.arrivalTime, style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    _ticketDetail('DATE', DateFormat('dd MMM yyyy').format(b.route.travelDate)),
                    _ticketDetail('BUS', b.busName),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _ticketDetail('TYPE', b.busType.replaceAll('_', ' ')),
                    _ticketDetail('OPERATOR', b.operatorName),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1),
                ),

                // Seats
                // Added const here to fix the lint warnings
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('PASSENGERS',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                      fontWeight: FontWeight.w700, color: AppColors.textSecondaryLight, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 8),
                ...b.passengers.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(p.name, style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 13, color: AppColors.textPrimaryLight))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(gradient: AppColors.blueToTeal,
                          borderRadius: BorderRadius.circular(8)),
                        child: Text('Seat ${p.seatNumber}', style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ],
                  ),
                )),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Paid', style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight)),
                    Text('₹${b.payment.totalAmount.toStringAsFixed(0)}', style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primaryNavy)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ticketDetail(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 9.5,
            fontWeight: FontWeight.w700, color: AppColors.textHintLight, letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
            fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
        ],
      ),
    );
  }
}