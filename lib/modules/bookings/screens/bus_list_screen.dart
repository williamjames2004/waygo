import 'package:flutter/material.dart';
import 'package:waygo/modules/bookings/models/busstand_model.dart';
import 'package:waygo/modules/bookings/models/demanded_trip_model.dart';
import 'package:waygo/modules/bookings/screens/bus_details_screen.dart';
import 'package:waygo/modules/bookings/screens/create_demand_trip_screen.dart';
import 'package:waygo/modules/bookings/screens/demand_reservation_screen.dart';
import 'package:waygo/modules/bookings/services/demand_service.dart';
import 'package:waygo/modules/bookings/services/location_service.dart';
import '../models/route_model.dart';
import '../services/booking_service.dart';
import '../widgets/bus_card.dart';

class BusListScreen extends StatefulWidget {
  final String passengerId;
  final String startingDistrictId;
  final String endingDistrictId;
  final String startingBusstandId;
  final String endingBusstandId;
  final String? startingBusstopId;
  final String? endingBusstopId;
  final String journeyDate;

  const BusListScreen({
    super.key,
    required this.passengerId,
    required this.startingDistrictId,
    required this.endingDistrictId,
    required this.startingBusstandId,
    required this.endingBusstandId,
    this.startingBusstopId,
    this.endingBusstopId,
    required this.journeyDate,
  });

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  final BookingService _bookingService = BookingService();

  List<RouteModel> _routes = [];

  bool _loading = true;
  String? _error;

  final DemandService _demandService = DemandService();
  final LocationService _locationService = LocationService();

  List<DemandedTripModel> _demandedTrips = [];
  List<BusStandModel> _allBusStands = [];

  bool _demandLoading = false;
  String? _demandError;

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
      // STEP 1: Search regular buses.
      final routes = await _bookingService.searchRoutes(
        startingBusstandId: widget.startingBusstandId,
        endingBusstandId: widget.endingBusstandId,
      );

      final matchingRoutes = routes.where((route) {
        if (route.travelDate == null ||
            !_isSameDate(route.travelDate!, widget.journeyDate)) {
          return false;
        }

        final startStopId = widget.startingBusstopId;
        final endStopId = widget.endingBusstopId;

        if (startStopId == null && endStopId == null) {
          return true;
        }

        final startingStop = startStopId == null
            ? null
            : route.stops
            .where((stop) => stop.busstopId == startStopId)
            .firstOrNull;

        final endingStop = endStopId == null
            ? null
            : route.stops
            .where((stop) => stop.busstopId == endStopId)
            .firstOrNull;

        if (startStopId != null && startingStop == null) {
          return false;
        }

        if (endStopId != null && endingStop == null) {
          return false;
        }

        if (startingStop != null &&
            endingStop != null &&
            startingStop.sequence >= endingStop.sequence) {
          return false;
        }

        return true;
      }).toList();

      if (!mounted) return;

      // STEP 2: Regular buses found.
      if (matchingRoutes.isNotEmpty) {
        setState(() {
          _routes = matchingRoutes;
          _loading = false;
        });
        return;
      }

      // STEP 3: No regular buses. Load demanded trips.
      setState(() {
        _routes = [];
        _loading = false;
      });

      await _loadDemandedTrips();

    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }



  Future<void> _loadDemandedTrips() async {
    setState(() {
      _demandLoading = true;
      _demandError = null;
    });

    try {
      final trips = await _demandService.searchDemandedTrips(
        startingBusstandId: widget.startingBusstandId,
        endingBusstandId: widget.endingBusstandId,
      );

      final matchingTrips = trips.where((trip) {
        if (trip.requestedDate == null) return false;

        return _isSameDate(
          trip.requestedDate!,
          widget.journeyDate,
        );
      }).toList();

      // Load stand names for displaying locations.
      try {
        final results = await Future.wait([
          _locationService.getBusStands(
            widget.startingDistrictId,
          ),
          _locationService.getBusStands(
            widget.endingDistrictId,
          ),
        ]);

        _allBusStands = [
          ...results[0],
          ...results[1],
        ];
      } catch (_) {
        // Keep the trip list usable; IDs are used as fallback names.
      }

      if (!mounted) return;

      setState(() {
        _demandedTrips = matchingTrips;
        _demandLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _demandError = e.toString();
        _demandLoading = false;
      });
    }
  }

  String _getStandName(String busstandId) {
    final matches = _allBusStands.where(
          (stand) => stand.busstandId == busstandId,
    );

    return matches.isNotEmpty
        ? matches.first.busstandName
        : busstandId;
  }

  Future<void> _openCreateDemandTrip() async {
    final createdTrip = await Navigator.push<DemandedTripModel>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateDemandTripScreen(
          startingBusstandId: widget.startingBusstandId,
          endingBusstandId: widget.endingBusstandId,
          startingBusstandName:
          _getStandName(widget.startingBusstandId),
          endingBusstandName:
          _getStandName(widget.endingBusstandId),
          journeyDate: widget.journeyDate,
        ),
      ),
    );

    if (createdTrip != null && mounted) {
      await _loadDemandedTrips();
    }
  }

  void _openDemandReservation(DemandedTripModel trip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DemandReservationScreen(
          trip: trip,
          passengerId: widget.passengerId,
          startingBusstandName:
          _getStandName(trip.startingBusstandId),
          endingBusstandName:
          _getStandName(trip.endingBusstandId),
        ),
      ),
    );
  }
  Widget _buildDemandedTripsContent() {
    if (_demandLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_demandError != null) {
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
                'Unable to load demanded trips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _demandError!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadDemandedTrips,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_demandedTrips.isEmpty) {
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
                'No matching buses found',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'There are no regular buses or existing '
                    'demanded trips for your selected journey.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _openCreateDemandTrip,
                  icon: const Icon(Icons.add),
                  label: const Text('Create a Demand Trip'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _demandedTrips.length,
      itemBuilder: (context, index) {
        final trip = _demandedTrips[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openDemandReservation(trip),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.directions_bus,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          trip.demandTripId,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        trip.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 24),

                  Text(
                    '${_getStandName(trip.startingBusstandId)} '
                        '→ ${_getStandName(trip.endingBusstandId)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 6),
                      Text(widget.journeyDate),
                      const SizedBox(width: 20),
                      const Icon(Icons.access_time, size: 16),
                      const SizedBox(width: 6),
                      Text(trip.requestedDepartureTime),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.people_outline, size: 18),
                      const SizedBox(width: 6),
                      Text('${trip.totalDemand} passengers requested'),
                      const Spacer(),
                      const Text(
                        'View & Reserve',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool _isSameDate(DateTime routeDate, String requestedDate) {
    final date = routeDate.toLocal();

    final formattedDate =
        '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    return formattedDate == requestedDate;
  }

  void _openBusDetails(RouteModel route) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BusDetailsScreen(
          route: route,
          passengerId: widget.passengerId,
          startingBusstopId: widget.startingBusstopId ?? 'NA',
          endingBusstopId: widget.endingBusstopId ?? 'NA',
          journeyDate: widget.journeyDate,
          onProceed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Seat booking screen is coming next.'),
              ),
            );
          },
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
      return _buildDemandedTripsContent();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _routes.length,
      itemBuilder: (context, index) {
        final route = _routes[index];

        return BusCard(
          route: route,
          onTap: () => _openBusDetails(route),
        );
      },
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
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Journey date: ${widget.journeyDate}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (!_loading && _error == null)
                  Text(
                    '${_routes.length} buses',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }
}
