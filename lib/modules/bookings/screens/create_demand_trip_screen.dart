
import 'package:flutter/material.dart';

import '../models/demanded_trip_model.dart';
import '../services/demand_service.dart';

class CreateDemandTripScreen extends StatefulWidget {
  final String startingBusstandId;
  final String endingBusstandId;
  final String startingBusstandName;
  final String endingBusstandName;
  final String journeyDate;

  const CreateDemandTripScreen({
    super.key,
    required this.startingBusstandId,
    required this.endingBusstandId,
    required this.startingBusstandName,
    required this.endingBusstandName,
    required this.journeyDate,
  });

  @override
  State<CreateDemandTripScreen> createState() =>
      _CreateDemandTripScreenState();
}

class _CreateDemandTripScreenState
    extends State<CreateDemandTripScreen> {
  final DemandService _demandService = DemandService();

  late DateTime _selectedDate;
  TimeOfDay? _selectedTime;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.parse(widget.journeyDate);
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(
        const Duration(days: 1),
      ),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (selected != null) {
      setState(() {
        _selectedDate = selected;
      });
    }
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (selected != null) {
      setState(() {
        _selectedTime = selected;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _submit() async {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a departure time.'),
        ),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final time =
          '${_selectedTime!.hour.toString().padLeft(2, '0')}:'
          '${_selectedTime!.minute.toString().padLeft(2, '0')}';

      final DemandedTripModel trip =
      await _demandService.createDemandedTrip(
        startingBusstandId: widget.startingBusstandId,
        endingBusstandId: widget.endingBusstandId,
        requestedDate: _formatDate(_selectedDate),
        requestedDepartureTime: time,
      );

      if (!mounted) return;

      Navigator.pop(context, trip);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to create demanded trip: $e'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Demand Trip'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'No existing demanded trip was found for this journey.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create a trip request by choosing your preferred '
                  'travel date and departure time.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            _buildLocationTile(
              'From',
              widget.startingBusstandName,
              widget.startingBusstandId,
            ),
            const SizedBox(height: 12),
            _buildLocationTile(
              'To',
              widget.endingBusstandName,
              widget.endingBusstandId,
            ),

            const SizedBox(height: 24),

            const Text(
              'Requested Date',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _submitting ? null : _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(_formatDate(_selectedDate)),
            ),

            const SizedBox(height: 20),

            const Text(
              'Preferred Departure Time',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _submitting ? null : _pickTime,
              icon: const Icon(Icons.access_time),
              label: Text(
                _selectedTime == null
                    ? 'Select departure time'
                    : _selectedTime!.format(context),
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.add),
                label: Text(
                  _submitting
                      ? 'Creating...'
                      : 'Create Demand Trip',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationTile(
      String label,
      String name,
      String id,
      ) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on_outlined),
        title: Text(label),
        subtitle: Text(
          '$name ($id)',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
