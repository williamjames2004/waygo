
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
    final colors = Theme.of(context).colorScheme;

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
                    _buildLocationIcon(context, point),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: point.isPassed
                              ? colors.primary
                              : colors.outlineVariant,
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
                    top: 5,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.name,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                          fontWeight: point.isCurrent
                              ? FontWeight.bold
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        point.isCurrent
                            ? 'Bus is currently here'
                            : point.isPassed
                            ? 'Passed'
                            : point.isBusStand
                            ? 'Bus stand'
                            : 'Bus stop',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color: point.isCurrent || point.isPassed
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: point.isCurrent
                              ? FontWeight.w700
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

  Widget _buildLocationIcon(
      BuildContext context,
      TrackTimelinePoint point,
      ) {
    final colors = Theme.of(context).colorScheme;

    if (point.isCurrent) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          Icons.directions_bus_rounded,
          color: colors.onPrimary,
          size: 22,
        ),
      );
    }

    if (point.isPassed) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: colors.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          color: colors.onPrimary,
          size: 18,
        ),
      );
    }

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.outline,
          width: 2,
        ),
      ),
      child: Icon(
        point.isBusStand
            ? Icons.directions_bus_rounded
            : Icons.location_on_outlined,
        size: 16,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}