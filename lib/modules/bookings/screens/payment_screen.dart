
import 'package:flutter/material.dart';

import '../models/route_model.dart';
import '../models/reservation_model.dart';
import '../services/payment_service.dart';
import 'payment_confirmation_screen.dart';

class PaymentScreen extends StatefulWidget {
  final ReservationModel reservation;
  final RouteModel route;
  final String passengerId;
  final String journeyDate;

  const PaymentScreen({
    super.key,
    required this.reservation,
    required this.route,
    required this.passengerId,
    required this.journeyDate,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();

  final TextEditingController _transactionController =
  TextEditingController();

  Map<String, dynamic>? _passenger;
  Map<String, dynamic>? _bus;

  DateTime? _paymentDate;
  TimeOfDay? _paymentTime;

  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _paymentDate = DateTime.now();
    _paymentTime = TimeOfDay.now();

    _loadDetails();
  }

  @override
  void dispose() {
    _transactionController.dispose();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _paymentService.getPassengerById(widget.passengerId),
        _paymentService.getBusById(widget.reservation.busId),
      ]);

      if (!mounted) return;

      setState(() {
        _passenger = results[0];
        _bus = results[1];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String get _fromLocation {
    final stopId = widget.reservation.startingBusstopId;

    return stopId.isNotEmpty
        ? stopId
        : widget.reservation.startingBusstandId;
  }

  String get _toLocation {
    final stopId = widget.reservation.endingBusstopId;

    return stopId.isNotEmpty
        ? stopId
        : widget.reservation.endingBusstandId;
  }

  String get _selectedSeatNumbers {
    final seats = widget.reservation.seats
        .map((seat) => seat.seatNo)
        .toList()
      ..sort();

    return seats.join(', ');
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _selectPaymentDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _paymentDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (selected != null) {
      setState(() {
        _paymentDate = selected;
      });
    }
  }

  Future<void> _selectPaymentTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _paymentTime ?? TimeOfDay.now(),
    );

    if (selected != null) {
      setState(() {
        _paymentTime = selected;
      });
    }
  }


  Future<void> _submitPayment() async {
    final transactionId = _transactionController.text.trim();

    if (transactionId.isEmpty) {
      _showMessage('Please enter your transaction ID.');
      return;
    }

    setState(() => _submitting = true);

    try {
      final response = await _paymentService.createPayment(
        passengerId: widget.passengerId,
        reservationId: widget.reservation.reservationId,
        busId: widget.route.busId,
        routeId: widget.route.routeId,
        amount: widget.reservation.amount,
        transactionId: transactionId,
      );

      if (!mounted) return;

      final payment = Map<String, dynamic>.from(
        response['payment'] ?? {},
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment details submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentConfirmationScreen(
            payment: payment,
            reservation: widget.reservation,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to submit payment details: $e');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not available' : value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _detailRow(
              'Passenger ID',
              widget.reservation.passengerId,
            ),
            _detailRow(
              'Passenger Name',
              _passenger?['name']?.toString() ?? '',
            ),
            _detailRow(
              'Bus',
              _bus?['busName']?.toString() ?? '',
            ),
            _detailRow('Bus ID', widget.reservation.busId),
            _detailRow('Journey Date', widget.journeyDate),
            _detailRow('From', _fromLocation),
            _detailRow('To', _toLocation),
            _detailRow('Seat Numbers', _selectedSeatNumbers),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                Text(
                  '₹${widget.reservation.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Make Payment',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            Image.asset(
              'assets/images/qrcode.jpeg',
              width: 220,
              height: 220,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 12),

            const Text(
              'Scan the QR code and complete your payment.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _selectPaymentDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _paymentDate == null
                      ? 'Select Payment Date'
                      : 'Date: ${_formatDate(_paymentDate!)}',
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _selectPaymentTime,
                icon: const Icon(Icons.access_time),
                label: Text(
                  _paymentTime == null
                      ? 'Select Payment Time'
                      : 'Time: ${_paymentTime!.format(context)}',
                ),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _transactionController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Transaction ID',
                hintText: 'Enter your transaction ID',
                prefixIcon: Icon(Icons.receipt_long),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submitPayment,
                icon: _submitting
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.payment),
                label: Text(
                  _submitting ? 'Submitting Details...' : 'Submit Payment'
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load payment details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadDetails,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            children: [
              _buildBookingDetails(),
              const SizedBox(height: 16),
              _buildPaymentForm(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),
      body: _buildContent(),
    );
  }
}