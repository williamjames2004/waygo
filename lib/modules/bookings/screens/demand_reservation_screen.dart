
import 'package:flutter/material.dart';

import '../models/busstop_model.dart';
import '../models/demanded_trip_model.dart';
import '../services/demand_service.dart';
import '../services/location_service.dart';

class DemandReservationScreen extends StatefulWidget {
  final DemandedTripModel trip;
  final String passengerId;
  final String startingBusstandName;
  final String endingBusstandName;

  const DemandReservationScreen({
    super.key,
    required this.trip,
    required this.passengerId,
    required this.startingBusstandName,
    required this.endingBusstandName,
  });

  @override
  State<DemandReservationScreen> createState() =>
      _DemandReservationScreenState();
}

class _DemandReservationScreenState
    extends State<DemandReservationScreen> {
  final LocationService _locationService = LocationService();
  final DemandService _demandService = DemandService();

  List<BusStopModel> _startingStops = [];
  List<BusStopModel> _endingStops = [];

  BusStopModel? _selectedStartingStop;
  BusStopModel? _selectedEndingStop;

  int _passengerCount = 1;

  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStops();
  }

  Future<void> _loadStops() async {
    try {
      final results = await Future.wait([
        _locationService.getBusStops(
          widget.trip.startingBusstandId,
        ),
        _locationService.getBusStops(
          widget.trip.endingBusstandId,
        ),
      ]);

      if (!mounted) return;

      setState(() {
        _startingStops = results[0];
        _endingStops = results[1];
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

  Future<void> _submitReservation() async {
    if (_selectedStartingStop == null ||
        _selectedEndingStop == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your boarding and dropping stops.'),
        ),
      );
      return;
    }

    if (_selectedStartingStop!.busstopId ==
        _selectedEndingStop!.busstopId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Boarding and dropping stops cannot be the same.'),
        ),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await _demandService.createDemandReservation(
        demandTripId: widget.trip.demandTripId,
        passengerId: widget.passengerId,
        startingBusstopId: _selectedStartingStop!.busstopId,
        endingBusstopId: _selectedEndingStop!.busstopId,
        passengerCount: _passengerCount,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 48,
            ),
            title: const Text('Request Submitted'),
            content: const Text(
              "Demand Reservation Requested Successfully. "
                  "We'll notify you about the bus status and payment details.",
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Done'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to submit reservation: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  Widget _buildStopDropdown({
    required String label,
    required List<BusStopModel> stops,
    required BusStopModel? selectedStop,
    required ValueChanged<BusStopModel?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<BusStopModel>(
          value: selectedStop,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Select bus stop',
          ),
          items: stops.map((stop) {
            return DropdownMenuItem<BusStopModel>(
              value: stop,
              child: Text(
                '${stop.busstopName} (${stop.busstopId})',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: _submitting ? null : onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demand Reservation'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Unable to load bus stops:\n$_error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadStops,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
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
                    widget.trip.demandTripId,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${widget.startingBusstandName} → '
                        '${widget.endingBusstandName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Date: ${widget.trip.requestedDate == null ? 'Not available' : _formatDate(widget.trip.requestedDate!)}',
                  ),
                  Text(
                    'Departure: ${widget.trip.requestedDepartureTime}',
                  ),
                  Text('Status: ${widget.trip.status}'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildStopDropdown(
            label: 'Boarding Stop',
            stops: _startingStops,
            selectedStop: _selectedStartingStop,
            onChanged: (value) {
              setState(() {
                _selectedStartingStop = value;
              });
            },
          ),

          const SizedBox(height: 20),

          _buildStopDropdown(
            label: 'Dropping Stop',
            stops: _endingStops,
            selectedStop: _selectedEndingStop,
            onChanged: (value) {
              setState(() {
                _selectedEndingStop = value;
              });
            },
          ),

          const SizedBox(height: 24),

          const Text(
            'Number of Passengers',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              IconButton(
                onPressed: _submitting || _passengerCount <= 1
                    ? null
                    : () {
                  setState(() {
                    _passengerCount--;
                  });
                },
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$_passengerCount',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: _submitting
                    ? null
                    : () {
                  setState(() {
                    _passengerCount++;
                  });
                },
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed:
              _submitting ? null : _submitReservation,
              child: _submitting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text('Submit Demand Reservation'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    return '${local.year}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
