// seat_booking_screen.dart
import 'package:flutter/material.dart';
import 'package:waygo/modules/bookings/screens/payment_screen.dart';

import '../models/route_model.dart';
import '../models/reservation_model.dart';
import '../services/booking_service.dart';
import '../widgets/seat_layout.dart';

class SeatBookingScreen extends StatefulWidget {
  final RouteModel route;

  final String passengerId;
  final String startingBusstopId;
  final String endingBusstopId;

  final String journeyDate;

  const SeatBookingScreen({
    super.key,
    required this.route,
    required this.passengerId,
    required this.startingBusstopId,
    required this.endingBusstopId,
    required this.journeyDate,
  });

  @override
  State<SeatBookingScreen> createState() => _SeatBookingScreenState();
}

class _SeatBookingScreenState extends State<SeatBookingScreen> {
  final BookingService _bookingService = BookingService();

  List<ReservationModel> _reservations = [];

  final Set<int> _occupiedSeats = {};
  final Set<int> _pendingSeats = {};
  final Set<int> _selectedSeats = {};

  bool _loading = true;
  bool _submitting = false;
  String? _error;

  int? _startingSequence;
  int? _endingSequence;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  int? _getStopSequence(String busstopId) {
    for (final stop in widget.route.stops) {
      if (stop.busstopId == busstopId) {
        return stop.sequence;
      }
    }

    return null;
  }

  Future<void> _loadReservations() async {
    setState(() {
      _loading = true;
      _error = null;
      _selectedSeats.clear();
      _occupiedSeats.clear();
      _pendingSeats.clear();
    });

    try {
      for (final stop in widget.route.stops) {
        debugPrint(
          'Stop ID: "${stop.busstopId}" | Sequence: ${stop.sequence}',
        );
      }

      final startingSequence =
      _getStopSequence(widget.startingBusstopId);

      final endingSequence =
      _getStopSequence(widget.endingBusstopId);

      if (startingSequence == null || endingSequence == null) {
        throw Exception(
          'Selected boarding or dropping stop is not part of this route.',
        );
      }

      if (startingSequence >= endingSequence) {
        throw Exception(
          'The boarding stop must come before the dropping stop.',
        );
      }

      final reservations = await _bookingService.getBusReservations(
        widget.route.busId,
      );

      if (!mounted) return;

      setState(() {
        _startingSequence = startingSequence;
        _endingSequence = endingSequence;
        _reservations = reservations;
        _calculateSeatAvailability();
        _loading = false;
      });
    } catch (e) {
      debugPrint('SEAT BOOKING ERROR: $e');

      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  bool _isActiveReservation(ReservationModel reservation) {
    final status = reservation.bookingStatus.toLowerCase();

    return status == 'confirmed' ||
        status == 'pending_payment';
  }

  bool _isJourneyOverlapping({
    required int existingStart,
    required int existingEnd,
    required int requestedStart,
    required int requestedEnd,
  }) {
    // Journey intervals are treated as [start, end).
    // Passengers can share a seat when one journey ends
    // exactly where the next journey begins.
    return existingStart < requestedEnd &&
        requestedStart < existingEnd;
  }

  void _calculateSeatAvailability() {
    _occupiedSeats.clear();
    _pendingSeats.clear();

    final requestedStart = _startingSequence!;
    final requestedEnd = _endingSequence!;

    for (final reservation in _reservations) {
      if (!_isActiveReservation(reservation)) {
        continue;
      }

      final isPending =
          reservation.bookingStatus.toLowerCase() == 'pending_payment';

      for (final seat in reservation.seats) {
        int? existingStart =
        _getStopSequence(seat.startingBusstopId);

        int? existingEnd =
        _getStopSequence(seat.endingBusstopId);

        // Fallback to reservation-level journey details
        // if the individual seat does not contain stop IDs.
        existingStart ??=
            _getStopSequence(reservation.startingBusstopId);

        existingEnd ??=
            _getStopSequence(reservation.endingBusstopId);

        // If the journey segment cannot be determined,
        // block the seat conservatively.
        final overlaps = existingStart == null ||
            existingEnd == null
            ? true
            : _isJourneyOverlapping(
          existingStart: existingStart,
          existingEnd: existingEnd,
          requestedStart: requestedStart,
          requestedEnd: requestedEnd,
        );

        if (!overlaps) continue;

        if (isPending) {
          _pendingSeats.add(seat.seatNo);
        } else {
          _occupiedSeats.add(seat.seatNo);
        }
      }
    }

    // Confirmed bookings take priority if inconsistent
    // data contains both statuses for the same seat.
    _pendingSeats.removeAll(_occupiedSeats);
  }

  void _toggleSeat(int seatNumber) {
    if (_occupiedSeats.contains(seatNumber) ||
        _pendingSeats.contains(seatNumber)) {
      return;
    }

    setState(() {
      if (_selectedSeats.contains(seatNumber)) {
        _selectedSeats.remove(seatNumber);
      } else {
        _selectedSeats.add(seatNumber);
      }
    });
  }

  double get _totalAmount {
    return _selectedSeats.length * widget.route.price;
  }

  Future<void> _confirmBooking() async {
    if (_selectedSeats.isEmpty) {
      _showMessage('Please select at least one seat.');
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final reservation = await _bookingService.createReservation(
        passengerId: widget.passengerId,
        busId: widget.route.busId,
        routeId: widget.route.routeId,
        startingBusstandId: widget.route.startingBusstandId,
        endingBusstandId: widget.route.endingBusstandId,
        startingBusstopId: widget.startingBusstopId,
        endingBusstopId: widget.endingBusstopId,
        seatNumbers: _selectedSeats.toList()..sort(),
        amount: _totalAmount,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            reservation: reservation,
            route: widget.route,
            passengerId: widget.passengerId,
            journeyDate: widget.journeyDate,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Booking failed: $e');

      await _loadReservations();
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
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

  Widget _buildSummary() {
    final theme = Theme.of(context);
    final selectedSeatText = _selectedSeats.isEmpty
        ? 'None'
        : (_selectedSeats.toList()..sort()).join(', ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _summaryRow('Selected seats', selectedSeatText),

            _summaryRow(
              'Number of passengers',
              _selectedSeats.length.toString(),
            ),

            _summaryRow(
              'Fare per passenger',
              '₹${widget.route.price.toStringAsFixed(2)}',
            ),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '₹${_totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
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
                'Unable to load seat availability',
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
                onPressed: _loadReservations,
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
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.route.busId,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text('Journey date: ${widget.journeyDate}'),
                      Text(
                        '${widget.startingBusstopId} → '
                            '${widget.endingBusstopId}',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Select Your Seats',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      SeatLayout(
                        totalSeats: widget.route.totalSeats,
                        occupiedSeats: _occupiedSeats,
                        pendingSeats: _pendingSeats,
                        selectedSeats: _selectedSeats,
                        onSeatTap: _toggleSeat,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              _buildSummary(),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submitting || _selectedSeats.isEmpty
                      ? null
                      : _confirmBooking,
                  icon: _submitting
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.arrow_forward),
                  label: Text(
                    _submitting
                        ? 'Creating Reservation...'
                        : 'Continue to Payment',
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Seat availability may change while you are booking. '
                    'Your reservation must be successfully created before '
                    'proceeding to payment.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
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
        title: const Text('Select Seats'),
      ),
      body: _buildContent(),
    );
  }
}