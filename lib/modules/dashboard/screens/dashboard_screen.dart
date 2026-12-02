import 'package:flutter/material.dart';
import 'package:waygo/modules/bookings/screens/search_bus_screen.dart';
import 'package:waygo/modules/tickets/screens/ticket_screen.dart';
import 'package:waygo/modules/tracking/screens/track_search_screen.dart';
import '../../../core/utils/responsive.dart';
import '../pages/home_page.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/profile_drawer.dart';
import 'notifications_screen.dart';
import 'support_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic>? passenger;
  final String passengerId;

  const DashboardScreen({
    super.key,
    this.passenger,
    required this.passengerId
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  late final List<Widget> pages = [
    HomePage(
      passengerName: widget.passenger?['name'] ?? 'Passenger',
    ),
    SearchBusScreen(
      passengerId: widget.passengerId,
    ),
    const TrackSearchScreen(),
    TicketScreen(
      passengerId: widget.passengerId,
    ),
  ];

  final List<String> pageTitles = const [
    "Home",
    "Bookings",
    "Track",
    "Tickets",
  ];

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  void openSupport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SupportScreen(),
      ),
    );
  }

  void openProfileDrawer() {
    Scaffold.of(context).openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      appBar: DashboardAppBar(
        passengerName: widget.passenger?['name'] ?? 'Passenger',
        showActions: !isDesktop,
        onProfileTap: () {
          _scaffoldKey.currentState?.openDrawer();
        },
        onNotificationsTap: openNotifications,
        onSupportTap: openSupport,
      ),

      key: _scaffoldKey,

      drawer: ProfileDrawer(
        passenger: widget.passenger,
      ),

      body: Row(
        children: [
          if (isDesktop)
            if (isDesktop)
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  if (index == 4) {
                    openNotifications();
                  } else if (index == 5) {
                    openSupport();
                  } else {
                    setState(() {
                      selectedIndex = index;
                    });
                  }
                },
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: Text("Home"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    selectedIcon: Icon(Icons.calendar_month),
                    label: Text("Bookings"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.location_on_outlined),
                    selectedIcon: Icon(Icons.location_on),
                    label: Text("Track"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.confirmation_number_outlined),
                    selectedIcon: Icon(Icons.confirmation_number),
                    label: Text("Tickets"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.notifications_outlined),
                    selectedIcon: Icon(Icons.notifications),
                    label: Text("Notifications"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.support_agent_outlined),
                    selectedIcon: Icon(Icons.support_agent),
                    label: Text("Support"),
                  ),
                ],
              ),

          Expanded(
            child: IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),

      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: "Bookings",
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: "Track",
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: "Tickets",
          ),
        ],
      ),
    );
  }

  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();
}