
import 'package:flutter/material.dart';

import '../models/track_busstand_model.dart';
import '../services/track_service.dart';
import '../widgets/busstand_search_field.dart';
import 'track_bus_list_screen.dart';

class TrackSearchScreen extends StatefulWidget {
  const TrackSearchScreen({super.key});

  @override
  State<TrackSearchScreen> createState() => _TrackSearchScreenState();
}

class _TrackSearchScreenState extends State<TrackSearchScreen> {
  final TrackService _trackService = TrackService();

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  List<TrackBusStandModel> _busStands = [];

  TrackBusStandModel? _startingBusStand;
  TrackBusStandModel? _endingBusStand;

  DateTime _journeyDate = DateTime.now();

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBusStands();
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _loadBusStands() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final busStands = await _trackService.getBusStands();

      if (!mounted) return;

      setState(() {
        _busStands = busStands;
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

  void _onFromChanged(String value) {
    setState(() {
      _startingBusStand = null;
    });
  }

  void _onToChanged(String value) {
    setState(() {
      _endingBusStand = null;
    });
  }

  void _selectFrom(TrackBusStandModel stand) {
    setState(() {
      _startingBusStand = stand;
      _fromController.text = stand.busstandName;

      // Clear the destination if it is now the same as the origin.
      if (_endingBusStand?.busstandId == stand.busstandId) {
        _endingBusStand = null;
        _toController.clear();
      }
    });
  }

  void _selectTo(TrackBusStandModel stand) {
    setState(() {
      _endingBusStand = stand;
      _toController.text = stand.busstandName;
    });
  }

  Future<void> _selectJourneyDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _journeyDate,
      firstDate: DateTime.now().subtract(
        const Duration(days: 365),
      ),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _journeyDate = selectedDate;
      });
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  void _searchBuses() {
    if (_startingBusStand == null || _endingBusStand == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both departure and destination bus stands.'),
        ),
      );
      return;
    }

    if (_startingBusStand!.busstandId ==
        _endingBusStand!.busstandId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Departure and destination cannot be the same.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrackBusListScreen(
          startingBusStand: _startingBusStand!,
          endingBusStand: _endingBusStand!,
          journeyDate: _formatDate(_journeyDate),
        ),
      ),
    );
  }

  Widget _buildError() {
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
              'Unable to load bus stands',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Something went wrong.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loadBusStands,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSearchForm() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),

              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.location_searching_rounded,
                    size: 34,
                    color: colors.onPrimary,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'Track Your Bus',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'Find your bus and check its current location.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 30),

              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BusStandSearchField(
                        label: 'Departure',
                        hint: 'Enter departure bus stand',
                        controller: _fromController,
                        busStands: _busStands,
                        selectedBusStand: _startingBusStand,
                        excludedBusStandId:
                        _endingBusStand?.busstandId,
                        onChanged: _onFromChanged,
                        onSelected: _selectFrom,
                      ),

                      const SizedBox(height: 22),

                      BusStandSearchField(
                        label: 'Destination',
                        hint: 'Enter destination bus stand',
                        controller: _toController,
                        busStands: _busStands,
                        selectedBusStand: _endingBusStand,
                        excludedBusStandId:
                        _startingBusStand?.busstandId,
                        onChanged: _onToChanged,
                        onSelected: _selectTo,
                      ),

                      const SizedBox(height: 22),

                      Text(
                        'Journey Date',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 9),

                      InkWell(
                        onTap: _selectJourneyDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colors.outlineVariant,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: colors.surfaceContainerLow,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month_outlined),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _formatDate(_journeyDate),
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: colors.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: _searchBuses,
                          icon: const Icon(Icons.search_rounded),
                          label: const Text('Find Buses'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Select your departure, destination and journey date to track a bus.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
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
        title: const Text('Track Bus'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildError()
          : _buildSearchForm(),
    );
  }
}