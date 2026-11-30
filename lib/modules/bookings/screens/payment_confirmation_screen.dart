
import 'package:flutter/material.dart';

import '../models/reservation_model.dart';

class PaymentConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> payment;
  final ReservationModel reservation;

  const PaymentConfirmationScreen({
    super.key,
    required this.payment,
    required this.reservation,
  });

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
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

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return 'Not available';

    final date = DateTime.tryParse(value)?.toLocal();

    if (date == null) return value;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final seats = reservation.seats
        .map((seat) => seat.seatNo)
        .toList()
      ..sort();

    final paymentStatus =
        payment['paymentStatus']?.toString() ?? 'unknown';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Payment Confirmation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                const SizedBox(height: 24),

                Icon(
                  paymentStatus.toLowerCase() == 'paid'
                      ? Icons.check_circle
                      : Icons.error,
                  color: paymentStatus.toLowerCase() == 'paid'
                      ? Colors.green
                      : Colors.red,
                  size: 90,
                ),

                const SizedBox(height: 16),

                Text(
                  paymentStatus.toLowerCase() == 'paid'
                      ? 'Payment Successful!'
                      : 'Payment Status: $paymentStatus',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  paymentStatus.toLowerCase() == 'paid'
                      ? 'Your reservation has been confirmed.'
                      : 'Please contact support for assistance.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 28),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payment Details',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),

                        _detailRow(
                          'Payment ID',
                          payment['paymentId']?.toString() ?? '',
                        ),
                        _detailRow(
                          'Transaction ID',
                          payment['transactionId']?.toString() ?? '',
                        ),
                        _detailRow(
                          'Reservation ID',
                          payment['reservationId']?.toString() ?? '',
                        ),
                        _detailRow(
                          'Payment Date',
                          _formatDate(payment['paymentAt']?.toString()),
                        ),
                        _detailRow(
                          'Payment Status',
                          paymentStatus.toUpperCase(),
                        ),

                        const Divider(height: 24),

                        _detailRow(
                          'Passenger ID',
                          payment['passengerId']?.toString() ?? '',
                        ),
                        _detailRow(
                          'Bus ID',
                          payment['busId']?.toString() ?? '',
                        ),
                        _detailRow(
                          'Route ID',
                          payment['routeId']?.toString() ?? '',
                        ),
                        _detailRow(
                          'Booked Seats',
                          seats.join(', '),
                        ),
                        _detailRow(
                          'Total Seats',
                          reservation.totalSeats.toString(),
                        ),

                        const Divider(height: 24),

                        _detailRow(
                          'Total Amount',
                          '₹${(payment['amount'] as num?)?.toStringAsFixed(2) ?? reservation.amount.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.popUntil(
                        context,
                            (route) => route.isFirst,
                      );
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('Back to Home'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}