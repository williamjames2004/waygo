
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../services/trip_management_service.dart';

class TripFormDialog extends StatefulWidget {
  final String role;
  final String accountId;
  final Map<String, dynamic>? trip;

  const TripFormDialog({
    super.key,
    required this.role,
    required this.accountId,
    this.trip,
  });

  @override
  State<TripFormDialog> createState() => _TripFormDialogState();
}

class _TripFormDialogState extends State<TripFormDialog> {
  static const String _baseUrl =
      'https://waygo-uoqs.onrender.com/api';

  final _formKey = GlobalKey<FormState>();

  final _priceController = TextEditingController();
  final _seatsController = TextEditingController();

  List<Map<String, dynamic>> _districts = [];
  List<Map<String, dynamic>> _busStands = [];
  List<Map<String, dynamic>> _busStops = [];
  List<Map<String, dynamic>> _buses = [];

  String? _startingDistrictId;
  String? _endingDistrictId;
  String? _startingBusstandId;
  String? _endingBusstandId;
  String? _busId;

  String _category = 'PRIVATE';
  String _busType = 'NON_AC';

  DateTime _travelDate = DateTime.now().add(
    const Duration(days: 1),
  );

  TimeOfDay _departureTime = const TimeOfDay(
    hour: 8,
    minute: 0,
  );

  TimeOfDay _reachingTime = const TimeOfDay(
    hour: 13,
    minute: 0,
  );

  final List<_TripStopEntry> _stops = [];

  bool _loading = true;
  bool _submitting = false;
  String? _loadError;

  bool get isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _getJson(String endpoint) async {
    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
    );

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] == false) {
      throw Exception(
        decoded['message'] ?? 'Unable to load form data.',
      );
    }

    return decoded;
  }

  List<Map<String, dynamic>> _extractList(
      Map<String, dynamic> response,
      String key,
      ) {
    dynamic value = response[key] ?? response['data'];

    if (value is Map) {
      value = value[key] ?? value['items'];
    }

    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _loadFormData() async {
    try {
      final results = await Future.wait([
        _getJson('/districts'),
        _getJson('/busstands'),
        _getJson('/busstops'),
        _getJson(
          widget.role == 'owner'
              ? '/buses/owner/${widget.accountId}'
              : '/buses/driver/${widget.accountId}',
        ),
      ]);

      final districts = _extractList(results[0], 'districts');
      final busStands = _extractList(results[1], 'busstands');
      final busStops = _extractList(results[2], 'busstops');

      final busResponse = results[3];
      List<Map<String, dynamic>> buses;

      if (widget.role == 'owner') {
        buses = _extractList(busResponse, 'buses');
      } else {
        final bus = busResponse['bus'];
        buses = bus is Map
            ? [Map<String, dynamic>.from(bus)]
            : [];
      }

      if (buses.isEmpty) {
        throw Exception(
          'No bus is available for this account. '
              'Register or assign a bus before creating a trip.',
        );
      }

      if (!mounted) return;

      setState(() {
        _districts = districts;
        _busStands = busStands;
        _busStops = busStops;
        _buses = buses;

        _initializeExistingTrip();

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadError = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _initializeExistingTrip() {
    final trip = widget.trip;

    if (trip == null) {
      _busId = _buses.first['busId']?.toString();

      if (_busId != null) {
        _applySelectedBus();
      }

      _stops.add(_TripStopEntry());
      _stops.add(_TripStopEntry());
      return;
    }

    _startingDistrictId =
        trip['startingDistrictId']?.toString();
    _endingDistrictId =
        trip['endingDistrictId']?.toString();
    _startingBusstandId =
        trip['startingBusstandId']?.toString();
    _endingBusstandId =
        trip['endingBusstandId']?.toString();
    _busId = trip['busId']?.toString();

    _priceController.text = trip['price']?.toString() ?? '';
    _seatsController.text = trip['totalSeats']?.toString() ?? '';

    _category = trip['category']?.toString() ?? 'PRIVATE';
    _busType = trip['busType']?.toString() ?? 'NON_AC';

    final travelDate = DateTime.tryParse(
      trip['travelDate']?.toString() ?? '',
    );

    if (travelDate != null) {
      _travelDate = travelDate;
    }

    final departure = DateTime.tryParse(
      trip['departureTime']?.toString() ?? '',
    );

    if (departure != null) {
      _departureTime = TimeOfDay.fromDateTime(departure);
    }

    final reaching = DateTime.tryParse(
      trip['reachingTime']?.toString() ?? '',
    );

    if (reaching != null) {
      _reachingTime = TimeOfDay.fromDateTime(reaching);
    }

    final existingStops = trip['stops'] as List? ?? [];

    for (final item in existingStops) {
      if (item is! Map) continue;

      final stop = Map<String, dynamic>.from(item);

      _stops.add(
        _TripStopEntry(
          busstopId: stop['busstopId']?.toString(),
          departureDateTime: DateTime.tryParse(
            stop['departureDateTime']?.toString() ?? '',
          ),
        ),
      );
    }

    if (_stops.length < 2) {
      while (_stops.length < 2) {
        _stops.add(_TripStopEntry());
      }
    }
  }

  void _applySelectedBus() {
    final selectedBus = _selectedBus;

    if (selectedBus == null) return;

    _category = selectedBus['category']?.toString() ?? 'PRIVATE';
    _busType = selectedBus['busType']?.toString() ?? 'NON_AC';

    _seatsController.text =
        selectedBus['totalSeats']?.toString() ?? '';
  }

  Map<String, dynamic>? get _selectedBus {
    for (final bus in _buses) {
      if (bus['busId']?.toString() == _busId) {
        return bus;
      }
    }

    return null;
  }

  List<Map<String, dynamic>> _standsForDistrict(String? districtId) {
    if (districtId == null) return [];

    return _busStands.where((stand) {
      return stand['districtId']?.toString() == districtId;
    }).toList();
  }

  Future<void> _pickTravelDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _travelDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365 * 2),
      ),
    );

    if (selected != null) {
      setState(() => _travelDate = selected);
    }
  }

  Future<void> _pickTime({
    required bool departure,
    _TripStopEntry? stop,
  }) async {
    final initial = stop?.departureDateTime != null
        ? TimeOfDay.fromDateTime(stop!.departureDateTime!)
        : departure
        ? _departureTime
        : _reachingTime;

    final selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (selected == null) return;

    setState(() {
      if (stop != null) {
        stop.departureDateTime = DateTime(
          _travelDate.year,
          _travelDate.month,
          _travelDate.day,
          selected.hour,
          selected.minute,
        );
      } else if (departure) {
        _departureTime = selected;
      } else {
        _reachingTime = selected;
      }
    });
  }

  DateTime _combineDateAndTime(TimeOfDay time) {
    return DateTime(
      _travelDate.year,
      _travelDate.month,
      _travelDate.day,
      time.hour,
      time.minute,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  String? _required(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startingDistrictId == null ||
        _endingDistrictId == null ||
        _startingBusstandId == null ||
        _endingBusstandId == null ||
        _busId == null) {
      _showMessage('Please select all route details.');
      return;
    }

    if (_startingBusstandId == _endingBusstandId) {
      _showMessage(
        'Starting and ending bus stands must be different.',
      );
      return;
    }

    if (_stops.length < 2 ||
        _stops.any((stop) => stop.busstopId == null)) {
      _showMessage('Please select at least two route stops.');
      return;
    }

    final departure = _combineDateAndTime(_departureTime);
    final reaching = _combineDateAndTime(_reachingTime);

    if (!reaching.isAfter(departure)) {
      _showMessage(
        'Reaching time must be later than departure time.',
      );
      return;
    }

    setState(() => _submitting = true);

    final data = <String, dynamic>{
      'startingBusstandId': _startingBusstandId,
      'endingBusstandId': _endingBusstandId,
      'startingDistrictId': _startingDistrictId,
      'endingDistrictId': _endingDistrictId,
      'busId': _busId,
      'departureTime': departure.toIso8601String(),
      'reachingTime': reaching.toIso8601String(),
      'travelDate': DateTime(
        _travelDate.year,
        _travelDate.month,
        _travelDate.day,
      ).toIso8601String(),
      'totalSeats': int.parse(_seatsController.text.trim()),
      'price': double.parse(_priceController.text.trim()),
      'category': _category,
      'busType': _busType,
      'stops': List.generate(_stops.length, (index) {
        final stop = _stops[index];

        return {
          'busstopId': stop.busstopId,
          'sequence': index + 1,
          'departureDateTime':
          (stop.departureDateTime ??
              (index == 0
                  ? departure
                  : index == _stops.length - 1
                  ? reaching
                  : departure))
              .toIso8601String(),
        };
      }),
    };

    try {
      if (isEditing) {
        final routeId = widget.trip!['routeId']?.toString();

        if (routeId == null || routeId.isEmpty) {
          throw Exception('Route ID is missing.');
        }

        await TripManagementService.updateTrip(
          routeId: routeId,
          data: data,
        );
      } else {
        await TripManagementService.createTrip(data: data);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    String? hint,
  }) {
    final validValue = items.any((item) => item.value == value)
        ? value
        : null;

    return DropdownButtonFormField<String>(
      initialValue: validValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      hint: hint == null ? null : Text(hint),
      items: items,
      validator: (value) =>
      value == null ? 'Please select $label' : null,
      onChanged: onChanged,
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _dateTile({
    required String label,
    required String value,
    required VoidCallback onTap,
    IconData icon = Icons.schedule,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
        child: Text(value),
      ),
    );
  }

  Widget _responsiveFields(
      bool isWide,
      Widget first,
      Widget second,
      ) {
    if (!isWide) {
      return Column(
        children: [
          const SizedBox(height: 14),
          first,
          const SizedBox(height: 14),
          second,
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 14),
          Expanded(child: second),
        ],
      ),
    );
  }

  Widget _buildStopEditor(int index) {
    final stop = _stops[index];

    final stopItems = _busStops.map((item) {
      final id = item['busstopId']?.toString() ?? '';

      return DropdownMenuItem<String>(
        value: id,
        child: Text(
          item['busstopName']?.toString() ?? id,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }).toList();

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  child: Text('${index + 1}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Stop ${index + 1}',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                if (_stops.length > 2)
                  IconButton(
                    onPressed: () {
                      setState(() => _stops.removeAt(index));
                    },
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Remove stop',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _dropdown(
              label: 'Bus Stop',
              value: stop.busstopId,
              items: stopItems,
              onChanged: (value) {
                setState(() => stop.busstopId = value);
              },
            ),
            const SizedBox(height: 12),
            _dateTile(
              label: 'Stop departure time',
              value: stop.departureDateTime == null
                  ? 'Use trip departure time'
                  : _formatTime(
                TimeOfDay.fromDateTime(
                  stop.departureDateTime!,
                ),
              ),
              onTap: () => _pickTime(
                departure: true,
                stop: stop,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 700;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 850,
          maxHeight: 850,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Update Trip' : 'Create New Trip',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_loadError != null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _loading = true;
                                _loadError = null;
                              });
                              _loadFormData();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Route Details',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _responsiveFields(
                            isWide,
                            _dropdown(
                              label: 'Starting District',
                              value: _startingDistrictId,
                              items: _districts.map((district) {
                                final id =
                                district['districtId'].toString();

                                return DropdownMenuItem(
                                  value: id,
                                  child: Text(
                                    district['districtName'].toString(),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _startingDistrictId = value;
                                  _startingBusstandId = null;
                                });
                              },
                            ),
                            _dropdown(
                              label: 'Ending District',
                              value: _endingDistrictId,
                              items: _districts.map((district) {
                                final id =
                                district['districtId'].toString();

                                return DropdownMenuItem(
                                  value: id,
                                  child: Text(
                                    district['districtName'].toString(),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _endingDistrictId = value;
                                  _endingBusstandId = null;
                                });
                              },
                            ),
                          ),
                          _responsiveFields(
                            isWide,
                            _dropdown(
                              label: 'Starting Bus Stand',
                              value: _startingBusstandId,
                              items: _standsForDistrict(
                                _startingDistrictId,
                              ).map((stand) {
                                final id =
                                stand['busstandId'].toString();

                                return DropdownMenuItem(
                                  value: id,
                                  child: Text(
                                    stand['busstandName'].toString(),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _startingBusstandId = value;
                                });
                              },
                            ),
                            _dropdown(
                              label: 'Ending Bus Stand',
                              value: _endingBusstandId,
                              items: _standsForDistrict(
                                _endingDistrictId,
                              ).map((stand) {
                                final id =
                                stand['busstandId'].toString();

                                return DropdownMenuItem(
                                  value: id,
                                  child: Text(
                                    stand['busstandName'].toString(),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _endingBusstandId = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Bus Details',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _dropdown(
                            label: 'Select Bus',
                            value: _busId,
                            items: _buses.map((bus) {
                              final id = bus['busId'].toString();

                              return DropdownMenuItem(
                                value: id,
                                child: Text(
                                  '${bus['busName'] ?? id} '
                                      '(${bus['numberPlate'] ?? '-'})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _busId = value;
                                _applySelectedBus();
                              });
                            },
                          ),
                          _responsiveFields(
                            isWide,
                            _textField(
                              controller: _seatsController,
                              label: 'Total Seats',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                final seats =
                                int.tryParse(value ?? '');

                                if (seats == null || seats <= 0) {
                                  return 'Enter valid seats';
                                }

                                return null;
                              },
                            ),
                            _textField(
                              controller: _priceController,
                              label: 'Ticket Price',
                              keyboardType:
                              const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (value) {
                                final price =
                                double.tryParse(value ?? '');

                                if (price == null || price < 0) {
                                  return 'Enter valid price';
                                }

                                return null;
                              },
                            ),
                          ),
                          _responsiveFields(
                            isWide,
                            _dropdown(
                              label: 'Category',
                              value: _category,
                              items: const [
                                DropdownMenuItem(
                                  value: 'PRIVATE',
                                  child: Text('PRIVATE'),
                                ),
                                DropdownMenuItem(
                                  value: 'GOVERNMENT',
                                  child: Text('GOVERNMENT'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _category = value);
                                }
                              },
                            ),
                            _dropdown(
                              label: 'Bus Type',
                              value: _busType,
                              items: const [
                                DropdownMenuItem(
                                  value: 'NON_AC',
                                  child: Text('NON_AC'),
                                ),
                                DropdownMenuItem(
                                  value: 'AC',
                                  child: Text('AC'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _busType = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Schedule',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _responsiveFields(
                            isWide,
                            _dateTile(
                              label: 'Travel Date',
                              value: _formatDate(_travelDate),
                              icon: Icons.calendar_today_outlined,
                              onTap: _pickTravelDate,
                            ),
                            _dateTile(
                              label: 'Departure Time',
                              value: _formatTime(_departureTime),
                              onTap: () => _pickTime(departure: true),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _dateTile(
                            label: 'Reaching Time',
                            value: _formatTime(_reachingTime),
                            onTap: () => _pickTime(departure: false),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Route Stops',
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _stops.add(_TripStopEntry());
                                  });
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Add Stop'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...List.generate(
                            _stops.length,
                            _buildStopEditor,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'At least two stops are required. '
                                'Their sequence follows the order shown above.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (!_loading && _loadError == null)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : Text(
                      isEditing ? 'Save Changes' : 'Create Trip',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripStopEntry {
  String? busstopId;
  DateTime? departureDateTime;

  _TripStopEntry({
    this.busstopId,
    this.departureDateTime,
  });
}