import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/providers.dart';
import '../../widgets/booking/booking_card.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('My Bookings',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryLight)),
      ),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)),
        error: (e, _) => _errorState(ref),
        data: (bookings) {
          if (bookings.isEmpty) return _emptyState(context);

          // Group by upcoming / past
          final now = DateTime.now();
          final upcoming = bookings.where((b) =>
              b.status == 'confirmed' && b.route.travelDate.isAfter(now)).toList();
          final others = bookings.where((b) =>
              !(b.status == 'confirmed' && b.route.travelDate.isAfter(now))).toList();

          return RefreshIndicator(
            color: AppColors.primaryBlue,
            onRefresh: () => ref.read(bookingsProvider.notifier).loadBookings(),
            child: ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              children: [
                if (upcoming.isNotEmpty) ...[
                  _sectionHeader('Upcoming Trips'),
                  ...upcoming.map((b) => BookingCard(
                    booking: b,
                    onTap: () => context.push(AppRoutes.bookingDetail, extra: b.bookingId),
                  )),
                ],
                if (others.isNotEmpty) ...[
                  _sectionHeader('Past & Cancelled'),
                  ...others.map((b) => BookingCard(
                    booking: b,
                    onTap: () => context.push(AppRoutes.bookingDetail, extra: b.bookingId),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
      fontWeight: FontWeight.w700, color: AppColors.textSecondaryLight, letterSpacing: 0.3)),
  );

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.08), shape: BoxShape.circle,
              ),
              child: const Icon(Icons.confirmation_number_outlined,
                size: 44, color: AppColors.primaryBlue),
            ).animate().scale(),
            const SizedBox(height: 20),
            const Text('No bookings yet',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
                fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
            const SizedBox(height: 8),
            const Text('Your bus tickets will show up here once you book a trip',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                color: AppColors.textSecondaryLight, height: 1.5)),
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.blueToTeal, borderRadius: BorderRadius.circular(14)),
              child: ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Book Your First Trip',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                    fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textHintLight),
          const SizedBox(height: 12),
          const Text('Could not load bookings',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textSecondaryLight)),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => ref.read(bookingsProvider.notifier).loadBookings(),
            child: const Text('Retry', style: TextStyle(fontFamily: 'Poppins', color: AppColors.primaryBlue)),
          ),
        ],
      ),
    );
  }
}