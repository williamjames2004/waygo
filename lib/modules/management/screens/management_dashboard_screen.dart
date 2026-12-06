
import 'package:flutter/material.dart';
import 'package:waygo/modules/management/bus/screens/bus_management_screen.dart';
import 'package:waygo/modules/management/trips/screens/trip_management_screen.dart';

import '../services/management_auth_service.dart';
import 'management_login_screen.dart';

class ManagementDashboardScreen extends StatefulWidget {
  final String role;
  final Map<String, dynamic> account;

  const ManagementDashboardScreen({
    super.key,
    required this.role,
    required this.account,
  });

  @override
  State<ManagementDashboardScreen> createState() =>
      _ManagementDashboardScreenState();
}

class _ManagementDashboardScreenState
    extends State<ManagementDashboardScreen> {
  int _selectedIndex = 0;

  bool get isOwner => widget.role == 'owner';

  List<_ManagementMenuItem> get _menuItems {
    final items = <_ManagementMenuItem>[
      _ManagementMenuItem(
        title: 'Bus Management',
        icon: Icons.directions_bus_outlined,
      ),
      _ManagementMenuItem(
        title: 'Trip Management',
        icon: Icons.route_outlined,
      ),
      _ManagementMenuItem(
        title: isOwner ? 'Staff Management' : 'My Details',
        icon: Icons.people_outline,
      ),
    ];

    if (isOwner) {
      items.addAll([
        _ManagementMenuItem(
          title: 'Price Management',
          icon: Icons.currency_rupee,
        ),
        _ManagementMenuItem(
          title: 'Revenue Management',
          icon: Icons.bar_chart_outlined,
        ),
      ]);
    }

    return items;
  }

  String get _accountName {
    return (widget.account['name'] ??
        widget.account['ownerName'] ??
        widget.account['businessName'] ??
        widget.account['email'] ??
        'Management User')
        .toString();
  }

  Future<void> _logout() async {
    await ManagementAuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const ManagementLoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final theme = Theme.of(context);

    final pages = _menuItems.map((item) {
      if (item.title == 'Bus Management') {
        return BusManagementScreen(
          role: widget.role,
          accountId: widget.account['ownerId']?.toString() ??
              widget.account['driverId']?.toString() ??
              '',
        );
      }

      if (item.title == 'Trip Management') {
        return TripManagementScreen(
          role: widget.role,
          accountId: widget.account['ownerId']?.toString() ??
              widget.account['driverId']?.toString() ??
              '',
        );
      }

      return _ManagementPlaceholderPage(
        title: item.title,
        role: widget.role,
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WAYGO',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          if (isDesktop)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  '${_accountName} • ${widget.role.toUpperCase()}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          PopupMenuButton<String>(
            tooltip: 'Account',
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Text(_accountName),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 10),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isDesktop)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              labelType: NavigationRailLabelType.all,
              destinations: _menuItems.map((item) {
                return NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.title),
                );
              }).toList(),
            ),
          if (isDesktop)
            const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: _menuItems.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            label: item.title,
          );
        }).toList(),
      ),
    );
  }
}

class _ManagementMenuItem {
  final String title;
  final IconData icon;

  const _ManagementMenuItem({
    required this.title,
    required this.icon,
  });
}

class _ManagementPlaceholderPage extends StatelessWidget {
  final String title;
  final String role;

  const _ManagementPlaceholderPage({
    required this.title,
    required this.role,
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
            const Icon(
              Icons.construction_outlined,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$title screen will be implemented next.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Signed in as ${role.toUpperCase()}',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
