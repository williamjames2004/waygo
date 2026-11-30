
import 'package:flutter/material.dart';

import '../models/ticket_model.dart';

class TicketCard extends StatelessWidget {
  final TicketModel ticket;

  const TicketCard({
    super.key,
    required this.ticket,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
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

  Widget _statusBadge(String status) {
    final normalized = status.toLowerCase();

    final isConfirmed = normalized == 'confirmed';
    final color = isConfirmed ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seatNumbers = ticket.seats
        .map((seat) => seat.seatNo)
        .toList()
      ..sort();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              children: [
                const Icon(Icons.confirmation_number_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ticket.reservationId,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                _statusBadge(ticket.bookingStatus),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _detailRow('From', ticket.startingBusstopId),
                _detailRow('To', ticket.endingBusstopId),
                _detailRow('Bus ID', ticket.busId),
                _detailRow('Route ID', ticket.routeId),
                _detailRow('Seat Numbers', seatNumbers.join(', ')),
                _detailRow('Total Seats', ticket.totalSeats.toString()),
                _detailRow(
                  'Payment Status',
                  ticket.paymentStatus.toUpperCase(),
                ),
                _detailRow(
                  'Booking Date',
                  _formatDate(ticket.createdAt),
                ),

                const Divider(height: 28),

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
                      '₹${ticket.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}