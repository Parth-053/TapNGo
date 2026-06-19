import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/models.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;

  const BookingCard({super.key, required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusInfo = _statusInfo(booking.status);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(color: AppColors.primaryNavy.withOpacity(0.05),
            blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:        onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: booking ID + status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(booking.bookingId,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5,
                        fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color:        statusInfo.$2.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(statusInfo.$1,
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 10.5,
                          fontWeight: FontWeight.w700, color: statusInfo.$2)),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Route
                Row(
                  children: [
                    Expanded(
                      child: Text(booking.route.source,
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 17,
                          fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryTeal),
                    ),
                    Expanded(
                      child: Text(booking.route.destination,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 17,
                          fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Text(
                  '${DateFormat('dd MMM yyyy, EEE').format(booking.route.travelDate)} • ${booking.route.departureTime}',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                    color: AppColors.textSecondaryLight),
                ),

                const Divider(height: 24),

                // Bottom: bus info + fare
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(booking.busName,
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
                              fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
                          Text(
                            '${booking.passengers.length} passenger${booking.passengers.length > 1 ? 's' : ''} • '
                            '${booking.passengers.map((p) => p.seatNumber).join(", ")}',
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                              color: AppColors.textSecondaryLight),
                          ),
                        ],
                      ),
                    ),
                    Text('₹${booking.payment.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
                        fontWeight: FontWeight.w800, color: AppColors.primaryNavy)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }

  (String, Color) _statusInfo(String status) {
    switch (status) {
      case 'confirmed': return ('CONFIRMED', AppColors.success);
      case 'cancelled': return ('CANCELLED', AppColors.error);
      case 'completed': return ('COMPLETED', AppColors.info);
      default:           return ('PENDING', AppColors.warning);
    }
  }
}