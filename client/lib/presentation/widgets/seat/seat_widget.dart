import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/models.dart';

class SeatWidget extends StatelessWidget {
  final SeatModel seat;
  final VoidCallback onTap;

  const SeatWidget({super.key, required this.seat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final disabled = !seat.isAvailable && !seat.isSelected;

    Color bgColor;
    Color borderColor;
    Color iconColor;

    if (seat.isSelected) {
      bgColor = AppColors.seatSelected;
      borderColor = AppColors.seatSelected;
      iconColor = Colors.white;
    } else if (seat.status == 'booked') {
      bgColor = AppColors.seatBlocked;
      borderColor = AppColors.borderLight;
      iconColor = AppColors.seatBooked;
    } else if (seat.status == 'blocked') {
      bgColor = AppColors.warningLight;
      borderColor = AppColors.warning.withValues(alpha: 0.4);
      iconColor = AppColors.warning;
    } else if (seat.isLadies) {
      bgColor = AppColors.seatLadies.withValues(alpha: 0.12);
      borderColor = AppColors.seatLadies;
      iconColor = AppColors.seatLadies;
    } else {
      bgColor = AppColors.seatAvailable.withValues(alpha: 0.1);
      borderColor = AppColors.seatAvailable;
      iconColor = AppColors.seatAvailable;
    }

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Opacity(
        opacity: seat.status == 'booked' ? 0.5 : 1.0,
        child: Container(
          width: seat.isSleeper ? 56 : 38,
          height: seat.isSleeper ? 38 : 38,
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color:        bgColor,
            borderRadius: BorderRadius.circular(8),
            border:       Border.all(color: borderColor, width: 1.5),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                seat.seatNumber,
                style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: seat.isSelected ? Colors.white : iconColor,
                ),
              ),
              if (seat.isLadies && !seat.isSelected)
                const Positioned(
                  top: 2, right: 2,
                  child: Icon(Icons.female_rounded, size: 9, color: AppColors.seatLadies),
                ),
              if (seat.status == 'booked')
                Positioned(
                  child: Icon(Icons.lock_rounded, size: 12, color: AppColors.seatBooked.withValues(alpha: 0.6)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Seat Legend ─────────────────────────────────────────────────────────────
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    // Added const here, which makes the Row and all children implicitly const
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _LegendItem(color: AppColors.seatAvailable, label: 'Available'),
          SizedBox(width: 16),
          _LegendItem(color: AppColors.seatSelected, label: 'Selected'),
          SizedBox(width: 16),
          _LegendItem(color: AppColors.seatBooked, label: 'Booked'),
          SizedBox(width: 16),
          _LegendItem(color: AppColors.seatLadies, label: 'Ladies'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14, height: 14,
          decoration: BoxDecoration(
            color:        color.withValues(alpha: 0.15),
            border:       Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondaryLight,
        )),
      ],
    );
  }
}