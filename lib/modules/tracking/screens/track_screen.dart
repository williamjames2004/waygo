
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/track_busstand_model.dart';
import '../models/track_busstop_model.dart';
import '../models/track_route_model.dart';
import '../services/track_service.dart';
import '../widgets/bus_route_timeline.dart';

class TrackScreen extends StatefulWidget {
  final String routeId;

  const TrackScreen({
    super.key,
    required this.routeId,
  });

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  final TrackService _trackService = TrackService();

  List<TrackBusStandModel> _busStands = [];
  List<TrackBusStopModel> _busStops = [];

  TrackRouteModel? _route;

  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _autoRefreshEnabled = false;

  String? _errorMessage;

  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------
  // INITIAL DATA
  // --------------------------------------------------

  Future<void> _loadInitialData() async {
    try {
      final results = await Future.wait<dynamic>([
        _trackService.getBusStands(),
        _trackService.getBusStops(),
        _trackService.getRouteById(widget.routeId),
      ]);

      if (!mounted) return;

      _busStands = results[0] as List<TrackBusStandModel>;
      _busStops = results[1] as List<TrackBusStopModel>;
      _route = results[2] as TrackRouteModel;

      final currentIndex = _getCurrentLocationIndex(_route!);

      if (currentIndex == -1) {
        _returnToDashboard();
        return;
      }

      setState(() {
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // --------------------------------------------------
  // CURRENT LOCATION
  // --------------------------------------------------

  int _getCurrentLocationIndex(TrackRouteModel route) {
    final points = _buildTimelinePoints(
      route,
      currentIndex: -1,
    );

    // Completed buses are always placed at the final bus stand.
    if (route.status.toLowerCase() == 'completed') {
      return points.length - 1;
    }

    // currentStop determines the actual bus position.
    final currentStop = route.currentStop;

    if (currentStop == null || currentStop.isEmpty) {
      return -1;
    }

    return points.indexWhere(
          (point) => point.id == currentStop,
    );
  }

  // --------------------------------------------------
  // TIMELINE DATA
  // --------------------------------------------------

  List<TrackTimelinePoint> _buildTimelinePoints(
      TrackRouteModel route, {
        required int currentIndex,
      }) {
    final List<TrackTimelinePoint> points = [];

    // Starting bus stand.
    final startingStand = _busStands.firstWhere(
          (stand) => stand.busstandId == route.startingBusstandId,
      orElse: () => TrackBusStandModel(
        busstandId: route.startingBusstandId,
        busstandName: route.startingBusstandId,
        districtId: '',
        status: '',
      ),
    );

    points.add(
      TrackTimelinePoint(
        id: route.startingBusstandId,
        name: startingStand.busstandName,
        isBusStand: true,
        isCurrent: currentIndex == 0,
        isPassed: currentIndex > 0,
      ),
    );

    // Intermediate bus stops.
    for (final stop in route.stops) {
      final busStop = _busStops.firstWhere(
            (item) => item.busstopId == stop.busstopId,
        orElse: () => TrackBusStopModel(
          busstopId: stop.busstopId,
          busstopName: stop.busstopId,
          busstandId: '',
          districtId: '',
          status: '',
        ),
      );

      final index = points.length;

      points.add(
        TrackTimelinePoint(
          id: stop.busstopId,
          name: busStop.busstopName,
          isBusStand: false,
          isCurrent: currentIndex == index,
          isPassed: currentIndex > index,
        ),
      );
    }

    // Ending bus stand.
    final endingStand = _busStands.firstWhere(
          (stand) => stand.busstandId == route.endingBusstandId,
      orElse: () => TrackBusStandModel(
        busstandId: route.endingBusstandId,
        busstandName: route.endingBusstandId,
        districtId: '',
        status: '',
      ),
    );

    final endingIndex = points.length;

    points.add(
      TrackTimelinePoint(
        id: route.endingBusstandId,
        name: endingStand.busstandName,
        isBusStand: true,
        isCurrent: currentIndex == endingIndex,
        isPassed: currentIndex > endingIndex,
      ),
    );

    return points;
  }

  // --------------------------------------------------
  // REFRESH
  // --------------------------------------------------

  Future<void> _refreshRoute() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    try {
      final updatedRoute =
      await _trackService.getRouteById(widget.routeId);

      if (!mounted) return;

      final currentIndex = _getCurrentLocationIndex(updatedRoute);

      if (currentIndex == -1) {
        _returnToDashboard();
        return;
      }

      setState(() {
        _route = updatedRoute;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to refresh tracking information: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // AUTO REFRESH
  // --------------------------------------------------

  void _toggleAutoRefresh(bool enabled) {
    setState(() {
      _autoRefreshEnabled = enabled;
    });

    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;

    if (enabled) {
      _autoRefreshTimer = Timer.periodic(
        const Duration(seconds: 30),
            (_) => _refreshRoute(),
      );
    }
  }

  // --------------------------------------------------
  // NAVIGATION
  // --------------------------------------------------

  void _returnToDashboard() {
    if (!mounted) return;

    Navigator.of(context).popUntil(
          (route) => route.isFirst,
    );
  }

  // --------------------------------------------------
  // NAME HELPERS
  // --------------------------------------------------

  String _getStandName(String standId) {
    final stand = _busStands.where(
          (item) => item.busstandId == standId,
    );

    return stand.isNotEmpty
        ? stand.first.busstandName
        : standId;
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final route = _route;

    return Scaffold(

      appBar: AppBar(
        title: const Text('Track Bus'),
        actions: [
          if (!_isLoading && route != null) ...[
            if (!_autoRefreshEnabled)
              IconButton(
                tooltip: 'Refresh location',
                onPressed: _isRefreshing ? null : _refreshRoute,
                icon: _isRefreshing
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.refresh_rounded),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Auto',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Switch(
                  value: _autoRefreshEnabled,
                  onChanged: _toggleAutoRefresh,
                ),
              ],
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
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
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadInitialData,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final route = _route!;

    final currentIndex = _getCurrentLocationIndex(route);

    final timelinePoints = _buildTimelinePoints(
      route,
      currentIndex: currentIndex,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bus information.
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.directions_bus_rounded,
                          color: Theme.of(context).colorScheme.onPrimary,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              route.busId,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              route.routeId,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildStatusChip(route.status),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _buildJourneyInfo(
                          'Starting point',
                          _getStandName(
                            route.startingBusstandId,
                          ),
                          route.departureTime,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward,
                        color: Colors.grey,
                      ),
                      Expanded(
                        child: _buildJourneyInfo(
                          'Destination',
                          _getStandName(
                            route.endingBusstandId,
                          ),
                          route.reachingTime,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Timeline heading.
          Row(
            children: [
              const Icon(Icons.route),
              const SizedBox(width: 8),
              Text(
                'Bus Route',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Current location.
          if (currentIndex >= 0 &&
              currentIndex < timelinePoints.length)

            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Location',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            timelinePoints[currentIndex].name,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 20),

          // Timeline.
          BusRouteTimeline(
            points: timelinePoints,
          ),

          const SizedBox(height: 24),

          // Back to home.
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _returnToDashboard,
              icon: const Icon(Icons.home),
              label: const Text('Back to Home'),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildJourneyInfo(
      String title,
      String location,
      String time,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          location,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: const TextStyle(
            fontSize: 13,
          ),
        ),
      ],
    );
  }


  Widget _buildStatusChip(String status) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}