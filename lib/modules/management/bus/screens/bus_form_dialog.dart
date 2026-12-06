
import 'package:flutter/material.dart';

import '../../services/bus_management_service.dart';

class BusFormDialog extends StatefulWidget {
  final String ownerId;
  final Map<String, dynamic>? bus;

  const BusFormDialog({
    super.key,
    required this.ownerId,
    this.bus,
  });

  @override
  State<BusFormDialog> createState() => _BusFormDialogState();
}

class _BusFormDialogState extends State<BusFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _placeController;
  late final TextEditingController _numberPlateController;
  late final TextEditingController _seatsController;
  final _passwordController = TextEditingController();

  String _busType = 'NON_AC';
  String _category = 'PRIVATE';
  bool _submitting = false;

  bool get isEditing => widget.bus != null;

  @override
  void initState() {
    super.initState();

    final bus = widget.bus ?? {};

    _nameController = TextEditingController(
      text: bus['busName']?.toString() ?? '',
    );
    _phoneController = TextEditingController(
      text: bus['phone']?.toString() ?? '',
    );
    _emailController = TextEditingController(
      text: bus['email']?.toString() ?? '',
    );
    _placeController = TextEditingController(
      text: bus['place']?.toString() ?? '',
    );
    _numberPlateController = TextEditingController(
      text: bus['numberPlate']?.toString() ?? '',
    );
    _seatsController = TextEditingController(
      text: bus['totalSeats']?.toString() ?? '',
    );

    if (bus['busType'] == 'AC' || bus['busType'] == 'NON_AC') {
      _busType = bus['busType'];
    }

    if (bus['category'] == 'PRIVATE' ||
        bus['category'] == 'GOVERNMENT') {
      _category = bus['category'];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _placeController.dispose();
    _numberPlateController.dispose();
    _seatsController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final data = <String, dynamic>{
      'busName': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'place': _placeController.text.trim(),
      'numberPlate': _numberPlateController.text.trim(),
      'totalSeats': int.parse(_seatsController.text.trim()),
      'busType': _busType,
      'category': _category,
    };

    try {
      if (isEditing) {
        final busId = widget.bus!['busId']?.toString();

        if (busId == null || busId.isEmpty) {
          throw Exception('Bus ID is missing.');
        }

        await BusManagementService.updateBus(
          busId: busId,
          data: data,
        );
      } else {
        data.addAll({
          'ownerId': widget.ownerId,
          'password': _passwordController.text,
        });

        await BusManagementService.registerBus(data: data);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 650;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 650,
          maxHeight: 750,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Update Bus' : 'Register New Bus',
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
              const SizedBox(height: 8),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _responsiveFields(
                          isWide,
                          _field(
                            controller: _nameController,
                            label: 'Bus Name',
                            validator: _requiredValidator,
                          ),
                          _field(
                            controller: _numberPlateController,
                            label: 'Number Plate',
                            validator: _requiredValidator,
                          ),
                        ),
                        _responsiveFields(
                          isWide,
                          _field(
                            controller: _phoneController,
                            label: 'Contact Number',
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter contact number';
                              }
                              if (!RegExp(r'^[0-9]{10}$')
                                  .hasMatch(value.trim())) {
                                return 'Enter a valid 10-digit number';
                              }
                              return null;
                            },
                          ),
                          _field(
                            controller: _emailController,
                            label: 'Email Address',
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty) {
                                return 'Enter email address';
                              }
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email)) {
                                return 'Enter a valid email';
                              }
                              return null;
                            },
                          ),
                        ),
                        _responsiveFields(
                          isWide,
                          _field(
                            controller: _placeController,
                            label: 'Place',
                            validator: _requiredValidator,
                          ),
                          _field(
                            controller: _seatsController,
                            label: 'Total Seats',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              final seats = int.tryParse(value ?? '');
                              if (seats == null || seats <= 0) {
                                return 'Enter a valid seat count';
                              }
                              return null;
                            },
                          ),
                        ),
                        _responsiveFields(
                          isWide,
                          _dropdown(
                            label: 'Bus Type',
                            value: _busType,
                            items: const ['NON_AC', 'AC'],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _busType = value);
                              }
                            },
                          ),
                          _dropdown(
                            label: 'Category',
                            value: _category,
                            items: const ['PRIVATE', 'GOVERNMENT'],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _category = value);
                              }
                            },
                          ),
                        ),
                        if (!isEditing) ...[
                          const SizedBox(height: 14),
                          _field(
                            controller: _passwordController,
                            label: 'Bus Login Password',
                            obscureText: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter a password';
                              }
                              if (value.length < 6) {
                                return 'Password must contain at least 6 characters';
                              }
                              return null;
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : Text(isEditing ? 'Save Changes' : 'Register Bus'),
                ),
              ),
            ],
          ),
        ),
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

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
