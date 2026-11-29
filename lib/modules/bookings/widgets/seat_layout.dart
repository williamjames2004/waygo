import 'package:flutter/material.dart';

class SeatLayout extends StatelessWidget {
  final int totalSeats;
  final Set<int> occupiedSeats;
  final Set<int> pendingSeats;
  final Set<int> selectedSeats;
  final ValueChanged<int> onSeatTap;

  const SeatLayout({
    super.key,
    required this.totalSeats,
    required this.occupiedSeats,
    required this.pendingSeats,
    required this.selectedSeats,
    required this.onSeatTap,
  });

  Color _getSeatColor(int seatNumber) {
    if (occupiedSeats.contains(seatNumber)) {
      return Colors.red;
    }

    if (pendingSeats.contains(seatNumber)) {
      return Colors.orange;
    }

    if (selectedSeats.contains(seatNumber)) {
      return Colors.blue;
    }

    return Colors.green;
  }

  Widget _buildSeat(int seatNumber) {
    final isUnavailable = occupiedSeats.contains(seatNumber) ||
        pendingSeats.contains(seatNumber);

    final color = _getSeatColor(seatNumber);

    return InkWell(
      onTap: isUnavailable ? null : () => onSeatTap(seatNumber),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            seatNumber.toString(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = (totalSeats / 4).ceil();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_bus, size: 20),
              SizedBox(width: 8),
              Text(
                'FRONT / DRIVER',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rows * 5,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 10,
            crossAxisSpacing: 8,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final column = index % 5;
            final row = index ~/ 5;

            // The middle column is the aisle.
            if (column == 2) {
              return const SizedBox.shrink();
            }

            final seatNumber = row * 4 +
                (column < 2 ? column : column - 1) +
                1;

            if (seatNumber > totalSeats) {
              return const SizedBox.shrink();
            }

            return _buildSeat(seatNumber);
          },
        ),

        const SizedBox(height: 24),

        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _buildLegend(Colors.green, 'Available'),
            _buildLegend(Colors.blue, 'Selected'),
            _buildLegend(Colors.red, 'Booked'),
            _buildLegend(Colors.orange, 'Pending'),
          ],
        ),
      ],
    );
  }
}