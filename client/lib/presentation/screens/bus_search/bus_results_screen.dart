import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/bus/bus_card.dart';

enum _SortBy { priceLow, priceHigh, rating, departure }

class BusResultsScreen extends ConsumerStatefulWidget {
  final List<BusModel> buses;
  final String travelDate;

  const BusResultsScreen({super.key, required this.buses, required this.travelDate});

  @override
  ConsumerState<BusResultsScreen> createState() => _BusResultsScreenState();
}

class _BusResultsScreenState extends ConsumerState<BusResultsScreen> {
  _SortBy _sortBy = _SortBy.departure;
  String? _typeFilter;

  List<BusModel> get _filtered {
    var list = widget.buses.where((b) =>
        _typeFilter == null || b.busType == _typeFilter).toList();

    switch (_sortBy) {
      case _SortBy.priceLow:   list.sort((a, b) => a.fare.compareTo(b.fare)); break;
      case _SortBy.priceHigh:  list.sort((a, b) => b.fare.compareTo(a.fare)); break;
      case _SortBy.rating:     list.sort((a, b) => b.rating.compareTo(a.rating)); break;
      case _SortBy.departure:  list.sort((a, b) => a.departureTime.compareTo(b.departureTime)); break;
    }
    return list;
  }

  List<String> get _availableTypes =>
      widget.buses.map((b) => b.busType).toSet().toList();

  void _selectBus(BusModel bus) {
    ref.read(busProvider.notifier).selectBus(bus, travelDate: widget.travelDate);
    context.push(AppRoutes.seatSelection);
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    final headerRoute = widget.buses.isNotEmpty
        ? '${widget.buses.first.source} → ${widget.buses.first.destination}'
        : 'Search Results';
    final headerDate = DateTime.tryParse(widget.travelDate);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(headerRoute, style: const TextStyle(fontFamily: 'Poppins', fontSize: 15,
              fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
            if (headerDate != null)
              Text(DateFormat('dd MMM yyyy, EEE').format(headerDate),
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondaryLight)),
          ],
        ),
        actions: [
          PopupMenuButton<_SortBy>(
            icon: const Icon(Icons.sort_rounded, color: AppColors.primaryBlue),
            onSelected: (v) => setState(() => _sortBy = v),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _SortBy.departure, child: Text('Departure Time', style: TextStyle(fontFamily: 'Poppins', fontSize: 13))),
              PopupMenuItem(value: _SortBy.priceLow,  child: Text('Price: Low to High', style: TextStyle(fontFamily: 'Poppins', fontSize: 13))),
              PopupMenuItem(value: _SortBy.priceHigh, child: Text('Price: High to Low', style: TextStyle(fontFamily: 'Poppins', fontSize: 13))),
              PopupMenuItem(value: _SortBy.rating,    child: Text('Rating', style: TextStyle(fontFamily: 'Poppins', fontSize: 13))),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: widget.buses.isEmpty
          ? _emptyState()
          : Column(
              children: [
                if (_availableTypes.length > 1) _filterChips(),
                Expanded(
                  child: results.isEmpty
                      ? _noMatchState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: results.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, i) => SizedBox(
                            height: 230,
                            child: BusCard(bus: results[i], compact: false, onTap: () => _selectBus(results[i])),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _filterChips() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip('All', _typeFilter == null, () => setState(() => _typeFilter = null)),
            ..._availableTypes.map((t) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _chip(t.replaceAll('_', ' '), _typeFilter == t, () => setState(() => _typeFilter = t)),
            )),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.blueToTeal : null,
          color: selected ? null : AppColors.inputFillLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: 11.5,
          fontWeight: FontWeight.w600, color: selected ? Colors.white : AppColors.textSecondaryLight)),
      ),
    );
  }

  Widget _emptyState() {
    // FIX: Added `const` to the Center widget and its descendants
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_bus_filled_outlined, size: 64, color: AppColors.textHintLight),
            SizedBox(height: 16),
            Text('No buses found for this route',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight)),
            SizedBox(height: 8),
            Text('Try a different date or route',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5, color: AppColors.textSecondaryLight)),
          ],
        ),
      ),
    );
  }

  Widget _noMatchState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.filter_alt_off_rounded, size: 40, color: AppColors.textHintLight),
          const SizedBox(height: 10),
          const Text('No buses match this filter',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondaryLight)),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() => _typeFilter = null),
            child: const Text('Clear Filter', style: TextStyle(fontFamily: 'Poppins', color: AppColors.primaryBlue)),
          ),
        ],
      ),
    );
  }
}