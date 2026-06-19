import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

class _PassengerForm {
  final SeatModel seat;
  final nameCtrl = TextEditingController();
  final ageCtrl  = TextEditingController();
  String gender  = 'M';
  _PassengerForm(this.seat);
}

class PassengerDetailsScreen extends ConsumerStatefulWidget {
  const PassengerDetailsScreen({super.key});
  @override
  ConsumerState<PassengerDetailsScreen> createState() => _PassengerDetailsScreenState();
}

class _PassengerDetailsScreenState extends ConsumerState<PassengerDetailsScreen> {
  late List<_PassengerForm> _forms;
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String? _boardingPoint;
  String? _droppingPoint;

  Timer? _timer;
  int _secondsLeft = 600; // 10 minutes

  @override
  void initState() {
    super.initState();
    final state = ref.read(busProvider);
    _forms = state.selectedSeats.map((s) => _PassengerForm(s)).toList();

    final bus = state.selectedBus;
    if (bus != null) {
      _boardingPoint = bus.boardingPoints.isNotEmpty ? bus.boardingPoints.first.name : null;
      _droppingPoint = bus.droppingPoints.isNotEmpty ? bus.droppingPoints.first.name : null;
    }

    final user = ref.read(authProvider).user;
    _phoneCtrl.text = user?.phone ?? '';
    _emailCtrl.text = (user?.email.contains('.temp') ?? false) ? '' : (user?.email ?? '');

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        _onExpired();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _onExpired() {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Seats Released', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: const Text('Your seat hold has expired. Please select seats again.',
          style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(busProvider.notifier).clearSelection();
              context.go(AppRoutes.home);
            },
            child: const Text('Go Back', style: TextStyle(fontFamily: 'Poppins', color: AppColors.primaryBlue)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final f in _forms) { f.nameCtrl.dispose(); f.ageCtrl.dispose(); }
    _phoneCtrl.dispose(); _emailCtrl.dispose();
    super.dispose();
  }

  String get _timerText {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  bool _validate() {
    for (final f in _forms) {
      if (f.nameCtrl.text.trim().isEmpty) {
        _showError('Please enter name for seat ${f.seat.seatNumber}'); return false;
      }
      final age = int.tryParse(f.ageCtrl.text.trim());
      if (age == null || age < 1 || age > 100) {
        _showError('Enter valid age for seat ${f.seat.seatNumber}'); return false;
      }
    }
    if (_phoneCtrl.text.trim().length != 10) { _showError('Enter valid 10-digit phone'); return false; }
    if (!_emailCtrl.text.contains('@')) { _showError('Enter valid email'); return false; }
    if (_boardingPoint == null || _droppingPoint == null) { _showError('Select boarding & dropping point'); return false; }
    return true;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  void _proceedToPayment() {
    if (!_validate()) return;
    final state = ref.read(busProvider);
    final bus   = state.selectedBus!;

    final bookingData = {
      'busId':        bus.busId,
      'busName':      bus.busName,
      'busType':      bus.busType,
      'operatorName': bus.operatorName,
      'route': {
        'source':        bus.source,
        'destination':   bus.destination,
        'travelDate':    state.travelDate,
        'departureTime': bus.departureTime,
        'arrivalTime':   bus.arrivalTime,
        'duration':      bus.duration,
        'boardingPoint': _boardingPoint,
        'droppingPoint': _droppingPoint,
      },
      'passengers': _forms.map((f) => {
        'name':       f.nameCtrl.text.trim(),
        'age':        int.parse(f.ageCtrl.text.trim()),
        'gender':     f.gender,
        'seatNumber': f.seat.seatNumber,
        'deck':       f.seat.deck,
        'seatType':   f.seat.type,
      }).toList(),
      'providerFare':  bus.fare * _forms.length,
      'contactPhone':  '+91${_phoneCtrl.text.trim()}',
      'contactEmail':  _emailCtrl.text.trim(),
      'holdToken':     state.holdToken,
    };

    context.push(AppRoutes.payment, extra: bookingData);
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = _secondsLeft < 120;
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Passenger Details',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () async {
            final token = ref.read(busProvider).holdToken;
            if (token != null) {
              await ref.read(busRepositoryProvider).releaseSeats(token);
            }
            // Fix: Check context.mounted instead of just mounted
            if (!context.mounted) return;
            context.pop();
          },
        ),
      ),
      body: Column(
        children: [
          // Timer banner
          Container(
            width: double.infinity,
            color: isUrgent ? AppColors.errorLight : AppColors.infoLight,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined, size: 16,
                  color: isUrgent ? AppColors.error : AppColors.info),
                const SizedBox(width: 6),
                Text('Seats held for $_timerText',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5, fontWeight: FontWeight.w600,
                    color: isUrgent ? AppColors.error : AppColors.info)),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Passenger forms
                for (final f in _forms) _passengerCard(f),

                const SizedBox(height: 8),

                // Boarding/Dropping
                _sectionTitle('Boarding & Dropping Point'),
                _buildBoardingDropdown(),

                const SizedBox(height: 20),

                // Contact Info
                _sectionTitle('Contact Information'),
                _contactCard(),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 4),
    child: Text(t, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
      fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
  );

  Widget _passengerCard(_PassengerForm f) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(gradient: AppColors.blueToTeal, borderRadius: BorderRadius.circular(8)),
              child: Text('Seat ${f.seat.seatNumber}',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5,
                  fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: f.nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Full Name', hintText: 'e.g. Rahul Sharma'),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: f.ageCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Age'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: StatefulBuilder(
                builder: (context, setLocal) => Row(
                  children: [
                    _genderChip(f, 'M', 'Male', setLocal),
                    const SizedBox(width: 6),
                    _genderChip(f, 'F', 'Female', setLocal),
                  ],
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _genderChip(_PassengerForm f, String value, String label, StateSetter setLocal) {
    final selected = f.gender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setLocal(() => f.gender = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Changed withOpacity to withValues
            color: selected ? AppColors.primaryBlue.withValues(alpha: 0.1) : AppColors.inputFillLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppColors.primaryBlue : Colors.transparent),
          ),
          child: Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primaryBlue : AppColors.textSecondaryLight)),
        ),
      ),
    );
  }

  Widget _buildBoardingDropdown() {
    final bus = ref.read(busProvider).selectedBus!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.trip_origin_rounded, color: AppColors.primaryTeal, size: 20),
            title: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _boardingPoint,
                isExpanded: true,
                hint: const Text('Boarding Point', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                items: bus.boardingPoints.map((p) => DropdownMenuItem(
                  value: p.name,
                  child: Text('${p.name} • ${p.time}', style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                )).toList(),
                onChanged: (v) => setState(() => _boardingPoint = v),
              ),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.location_on_rounded, color: AppColors.error, size: 20),
            title: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _droppingPoint,
                isExpanded: true,
                hint: const Text('Dropping Point', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                items: bus.droppingPoints.map((p) => DropdownMenuItem(
                  value: p.name,
                  child: Text('${p.name} • ${p.time}', style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                )).toList(),
                onChanged: (v) => setState(() => _droppingPoint = v),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Phone Number', prefixText: '+91 ', counterText: '',
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address'),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Ticket will be sent to this email & phone',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 10.5, color: AppColors.textSecondaryLight)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final state = ref.watch(busProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        // Changed withOpacity to withValues
        boxShadow: [BoxShadow(color: AppColors.primaryNavy.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Amount', style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                    color: AppColors.textSecondaryLight)),
                  // Assuming totalFare is defined in your BusSearchState extension or getter.
                  Text('₹${(state.totalFare + 10).toStringAsFixed(0)}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 19,
                      fontWeight: FontWeight.w800, color: AppColors.primaryNavy)),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.blueToTeal, borderRadius: BorderRadius.circular(14)),
              child: ElevatedButton(
                onPressed: _proceedToPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Proceed to Payment',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5,
                    fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}