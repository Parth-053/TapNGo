import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/models.dart';

class BusCard extends StatelessWidget {
  final BusModel bus;
  final VoidCallback onTap;
  final bool compact; // true = horizontal chat card, false = full results card

  const BusCard({
    super.key, required this.bus, required this.onTap, this.compact = true,
  });

  static const _amenityIcons = {
    'WiFi': Icons.wifi_rounded,
    'Charging Point': Icons.bolt_rounded,
    'AC': Icons.ac_unit_rounded,
    'Blanket': Icons.bed_rounded,
    'Water Bottle': Icons.water_drop_rounded,
    'Snacks': Icons.fastfood_rounded,
    'Entertainment': Icons.movie_rounded,
    'Newspaper': Icons.article_rounded,
    'Basic Seating': Icons.event_seat_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width:  compact ? 268 : double.infinity,
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(18),
        border:       Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color:      AppColors.primaryNavy.withOpacity(0.06),
            blurRadius: 14, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:        onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: name + type badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        bus.busName,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 14.5,
                          fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    _RatingBadge(rating: bus.rating),
                  ],
                ),

                const SizedBox(height: 4),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient:     AppColors.blueToTeal,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    bus.busTypeLabel,
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 9.5,
                      fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.3,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Time row
                Row(
                  children: [
                    _TimeBlock(time: bus.departureTime, label: bus.source),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(Icons.directions_bus_rounded,
                            size: 14, color: AppColors.primaryTeal),
                          Container(
                            height: 1.5, margin: const EdgeInsets.symmetric(vertical: 2),
                            color: AppColors.borderLight,
                          ),
                          Text(bus.duration,
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 9,
                              color: AppColors.textSecondaryLight)),
                        ],
                      ),
                    ),
                    _TimeBlock(time: bus.arrivalTime, label: bus.destination, alignEnd: true),
                  ],
                ),

                const SizedBox(height: 12),

                // Amenities
                if (bus.amenities.isNotEmpty)
                  SizedBox(
                    height: 22,
                    child: Row(
                      children: bus.amenities.take(4).map((a) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Icon(
                            _amenityIcons[a] ?? Icons.check_circle_outline_rounded,
                            size: 16, color: AppColors.primaryBlue.withOpacity(0.6),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                const Spacer(),
                const Divider(height: 16),

                // Fare + CTA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('₹${bus.fare.toStringAsFixed(0)}',
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 18,
                            fontWeight: FontWeight.w800, color: AppColors.primaryNavy)),
                        Text('${bus.availableSeats} seats left',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                            color: bus.availableSeats < 10 ? AppColors.error : AppColors.textSecondaryLight,
                            fontWeight: FontWeight.w500)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        gradient:     AppColors.blueToTeal,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('Select',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                          fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return compact ? card : card.animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;
  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    final color = rating >= 4.3 ? AppColors.success
                : rating >= 3.5 ? AppColors.warning
                : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 12, color: color),
          const SizedBox(width: 2),
          Text(rating.toStringAsFixed(1),
            style: TextStyle(fontFamily: 'Poppins', fontSize: 10.5,
              fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String time, label;
  final bool alignEnd;
  const _TimeBlock({required this.time, required this.label, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(time, style: const TextStyle(fontFamily: 'Poppins', fontSize: 15,
          fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 10,
            color: AppColors.textSecondaryLight)),
      ],
    );
  }
}