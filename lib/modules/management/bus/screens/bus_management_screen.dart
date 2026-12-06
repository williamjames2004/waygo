
import 'package:flutter/material.dart';
import 'bus_form_dialog.dart';
import '../../services/bus_management_service.dart';

class BusManagementScreen extends StatefulWidget {
  final String role;
  final String accountId;

  const BusManagementScreen({
    super.key,
    required this.role,
    required this.accountId,
  });

  @override
  State<BusManagementScreen> createState() =>
      _BusManagementScreenState();
}

class _BusManagementScreenState extends State<BusManagementScreen> {
  List<Map<String, dynamic>> _buses = [];
  bool _loading = true;
  String? _error;

  bool get isOwner => widget.role == 'owner';

  @override
  void initState() {
    super.initState();
    _loadBuses();
  }

  Future<void> _loadBuses() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final buses = await BusManagementService.getBuses(
        role: widget.role,
        accountId: widget.accountId,
      );

      if (!mounted) return;

      setState(() {
        _buses = buses;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _openBusForm({
    Map<String, dynamic>? bus,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BusFormDialog(
        ownerId: widget.accountId,
        bus: bus,
      ),
    );

    if (saved == true) {
      await _loadBuses();
    }
  }

  Future<void> _deleteBus(Map<String, dynamic> bus) async {
    final busId = bus['busId']?.toString();

    if (busId == null || busId.isEmpty) {
      _showMessage('Bus ID is missing.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Bus?'),
        content: Text(
          'Are you sure you want to delete ${bus['busName'] ?? 'this bus'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await BusManagementService.deleteBus(
        busId: busId,
        ownerId: widget.accountId,
      );

      if (!mounted) return;

      _showMessage('Bus deleted successfully.');
      await _loadBuses();
    } catch (e) {
      if (!mounted) return;
      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1200
        ? 3
        : width >= 700
        ? 2
        : 1;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadBuses,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bus Management',
                                style: theme.textTheme.headlineSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isOwner
                                    ? 'Manage your registered buses.'
                                    : 'View your assigned bus details.',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (isOwner)
                          FilledButton.icon(
                            onPressed: () => _openBusForm(),
                            icon: const Icon(Icons.add),
                            label: const Text('Register Bus'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (!_loading && _error == null)
                      _BusSummaryCard(
                        count: _buses.length,
                        isOwner: isOwner,
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorView(
                  message: _error!,
                  onRetry: _loadBuses,
                ),
              )
            else if (_buses.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyBusView(
                    isOwner: isOwner,
                    onRegister: () => _openBusForm(),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 310, // Increased from 270
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final bus = _buses[index];

                        return _BusCard(
                          bus: bus,
                          isOwner: isOwner,
                          onEdit: () => _openBusForm(bus: bus),
                          onDelete: () => _deleteBus(bus),
                        );
                      },
                      childCount: _buses.length,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _BusSummaryCard extends StatelessWidget {
  final int count;
  final bool isOwner;

  const _BusSummaryCard({
    required this.count,
    required this.isOwner,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.directions_bus, size: 30, color: colors.onSurface),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count.toString(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                isOwner ? 'Registered buses' : 'Assigned bus',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BusCard extends StatelessWidget {
  final Map<String, dynamic> bus;
  final bool isOwner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BusCard({
    required this.bus,
    required this.isOwner,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final busName = bus['busName']?.toString() ?? 'Unnamed Bus';
    final busId = bus['busId']?.toString() ?? '-';
    final numberPlate = bus['numberPlate']?.toString() ?? '-';
    final busType = bus['busType']?.toString() ?? '-';
    final category = bus['category']?.toString() ?? '-';
    final seats = bus['totalSeats']?.toString() ?? '-';
    final status = bus['status']?.toString() ?? 'Unknown';

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.directions_bus_outlined),
                ),
                const Spacer(),
                _StatusChip(status: status),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              busName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$busId • $numberPlate',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            _BusInfoRow(label: 'Bus type', value: busType),
            _BusInfoRow(label: 'Category', value: category),
            _BusInfoRow(label: 'Total seats', value: seats),
            const Spacer(),
            if (isOwner) ...[
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Delete bus',
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ] else
              Text(
                'View only',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BusInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _BusInfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyBusView extends StatelessWidget {
  final bool isOwner;
  final VoidCallback onRegister;

  const _EmptyBusView({
    required this.isOwner,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.directions_bus_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              isOwner ? 'No buses registered' : 'No bus assigned',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isOwner
                  ? 'Register your first bus to get started.'
                  : 'There is currently no bus assigned to your driver account.',
              textAlign: TextAlign.center,
            ),
            if (isOwner) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRegister,
                icon: const Icon(Icons.add),
                label: const Text('Register Bus'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
