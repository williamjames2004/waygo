
import 'package:flutter/material.dart';

import '../models/track_busstand_model.dart';
import '../models/track_route_model.dart';
import '../services/track_service.dart';
import '../widgets/track_bus_card.dart';
import 'track_screen.dart';

class TrackBusListScreen extends StatefulWidget {
  final TrackBusStandModel startingBusStand;
  final TrackBusStandModel endingBusStand;
  final String journeyDate;

  const TrackBusListScreen({
    super.key,
    required this.startingBusStand,
    required this.endingBusStand,
    required this.journeyDate,
  });

  @override
  State<TrackBusListScreen> createState() => _TrackBusListScreenState();
}

class _TrackBusListScreenState extends State<TrackBusListScreen> {
  final TrackService _trackService = TrackService();

  List<TrackRouteModel> _routes = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchRoutes();
  }

  Future<void> _searchRoutes() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final routes = await _trackService.searchRoutes(
        startingBusstandId: widget.startingBusStand.busstandId,
        endingBusstandId: widget.endingBusStand.busstandId,
      );

      final matchingRoutes = routes.where((route) {
        if (route.travelDate == null) {
          return false;
        }

        return _isSameDate(route.travelDate!, widget.journeyDate);
      }).toList();

      if (!mounted) return;

      setState(() {
        _routes = matchingRoutes;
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

  bool _isSameDate(DateTime routeDate, String requestedDate) {
    final date = routeDate.toLocal();

    final formattedDate =
        '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    return formattedDate == requestedDate;
  }

  void _openTrackScreen(TrackRouteModel route) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrackScreen(
          routeId: route.routeId,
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
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load buses',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _searchRoutes,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_routes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.directions_bus_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'No buses found',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'No buses are available for this route and date.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _searchRoutes,
                icon: const Icon(Icons.refresh),
                label: const Text('Search Again'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _searchRoutes,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _routes.length,
        itemBuilder: (context, index) {
          final route = _routes[index];

          return TrackBusCard(
            route: route,
            onTap: () => _openTrackScreen(route),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Buses'),
      ),
      body: Column(
        children: [

      Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.trip_origin_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.startingBusStand.busstandName,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Container(
                  height: 18,
                  width: 2,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.endingBusStand.busstandName,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.journeyDate,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (!_loading && _error == null)
                    Text(
                      '${_routes.length} buses',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
          const Divider(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }
}
