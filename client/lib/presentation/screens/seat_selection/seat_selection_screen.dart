import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/seat/seat_widget.dart';

class SeatSelectionScreen extends ConsumerStatefulWidget {
  const SeatSelectionScreen({super.key});
  @override
  ConsumerState<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends ConsumerState<SeatSelectionScreen> {
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(busProvider);
      if (state.selectedBus != null && state.travelDate != null) {
        ref.read(busProvider.notifier)
            .loadSeatLayout(state.selectedBus!.busId, state.travelDate!);
      }
    });
  }

  Future<void> _onContinue() async {
    final state = ref.read(busProvider);
    if (state.selectedSeats.isEmpty) return;

    setState(() => _isHolding = true);
    final token = await ref.read(busProvider.notifier).holdSeats();
    setState(() => _isHolding = false);

    if (token != null && mounted) {
      context.push(AppRoutes.passengerDetails);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(busProvider).error ??
            'Selected seats are no longer available')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(busProvider);
    final bus   = state.selectedBus;

    if (bus == null) {
      return const Scaffold(body: Center(child: Text('No bus selected')));
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Your Seat',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
                fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
            Text(bus.busName,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                color: AppColors.textSecondaryLight)),
          ],
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : state.seatLayout == null
              ? const Center(child: Text('Unable to load seat layout'))
              : Column(
                  children: [
                    // Bus route summary
                    Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${bus.source} → ${bus.destination}',
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                              fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight)),
                          Text(
                            state.travelDate != null
                                ? DateFormat('dd MMM, EEE').format(DateTime.parse(state.travelDate!))
                                : '',
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                              color: AppColors.textSecondaryLight),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    const SeatLegend(),
                    const Divider(height: 1),

                    // Seat Layout
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: state.seatLayout!.upperDeck
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _DeckColumn(
                                    title: 'Lower Deck',
                                    seats: state.seatLayout!.lowerSeats,
                                    columns: 2,
                                  ),
                                  _DeckColumn(
                                    title: 'Upper Deck',
                                    seats: state.seatLayout!.upperSeats,
                                    columns: 2,
                                  ),
                                ],
                              )
                            : Center(
                                child: _DeckColumn(
                                  title: 'Seats',
                                  seats: state.seatLayout!.lowerSeats,
                                  columns: 4,
                                ),
                              ),
                      ),
                    ),

                    // Bottom Bar
                    _buildBottomBar(state),
                  ],
                ),
    );
  }

  Widget _buildBottomBar(BusSearchState state) {
    final selected = state.selectedSeats;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: AppColors.primaryNavy.withOpacity(0.08),
          blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.isEmpty ? 'No seat selected' : '${selected.length} Seat${selected.length > 1 ? "s" : ""} Selected',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.textSecondaryLight, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    selected.isEmpty
                        ? '—'
                        : selected.map((s) => s.seatNumber).join(', '),
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                      fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                  ),
                  if (selected.isNotEmpty)
                    Text('₹${state.totalFare.toStringAsFixed(0)}',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
                        fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight)),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: selected.isEmpty
                    ? const LinearGradient(colors: [AppColors.textHintLight, AppColors.textHintLight])
                    : AppColors.blueToTeal,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ElevatedButton(
                onPressed: (selected.isEmpty || _isHolding) ? null : _onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isHolding
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Continue',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                          fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckColumn extends ConsumerWidget {
  final String title;
  final List<SeatModel> seats;
  final int columns;

  const _DeckColumn({required this.title, required this.seats, required this.columns});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Group by row
    final Map<int, List<SeatModel>> rows = {};
    for (final s in seats) {
      rows.putIfAbsent(s.row, () => []).add(s);
    }
    final sortedRows = rows.keys.toList()..sort();

    return Column(
      children: [
        Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
          fontWeight: FontWeight.w700, color: AppColors.textSecondaryLight, letterSpacing: 0.5)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: sortedRows.map((rowNum) {
              final rowSeats = rows[rowNum]!..sort((a, b) => a.column.compareTo(b.column));
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < rowSeats.length; i++) ...[
                      SeatWidget(
                        seat: rowSeats[i],
                        onTap: () => ref.read(busProvider.notifier).toggleSeat(rowSeats[i]),
                      ),
                      // Aisle gap
                      if (columns == 4 && i == 1) const SizedBox(width: 14),
                      if (columns == 2 && i == 0) const SizedBox(width: 14),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}