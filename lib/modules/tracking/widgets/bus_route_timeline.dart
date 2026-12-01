
import 'package:flutter/material.dart';

class TrackTimelinePoint {
  final String id;
  final String name;
  final bool isBusStand;
  final bool isCurrent;
  final bool isPassed;

  const TrackTimelinePoint({
    required this.id,
    required this.name,
    required this.isBusStand,
    required this.isCurrent,
    required this.isPassed,
  });
}

class BusRouteTimeline extends StatelessWidget {
  final List<TrackTimelinePoint> points;

  const BusRouteTimeline({
    super.key,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: List.generate(points.length, (index) {
        final point = points[index];
        final isLast = index == points.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 48,
                child: Column(
                  children: [
                    _buildLocationIcon(point),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: point.isPassed
                              ? Colors.green
                              : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 8,
                    bottom: 28,
                    top: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: point.isCurrent
                              ? FontWeight.bold
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        point.isCurrent
                            ? 'Bus is currently here'
                            : point.isPassed
                            ? 'Passed'
                            : point.isBusStand
                            ? 'Bus stand'
                            : 'Bus stop',
                        style: TextStyle(
                          fontSize: 12,
                          color: point.isCurrent
                              ? Colors.green
                              : Colors.grey.shade600,
                          fontWeight: point.isCurrent
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLocationIcon(TrackTimelinePoint point) {
    if (point.isCurrent) {
      return Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.directions_bus,
          color: Colors.white,
          size: 22,
        ),
      );
    }

    if (point.isPassed) {
      return Container(
        width: 30,
        height: 30,
        decoration: const BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check,
          color: Colors.white,
          size: 18,
        ),
      );
    }

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.grey.shade400,
          width: 2,
        ),
      ),
      child: Icon(
        point.isBusStand
            ? Icons.directions_bus
            : Icons.location_on_outlined,
        size: 16,
        color: Colors.grey.shade500,
      ),
    );
  }
}