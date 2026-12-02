
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  final String passengerName;

  const HomePage({
    super.key,
    this.passengerName = "Passenger",
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void swapLocations() {
    final temp = fromController.text;

    setState(() {
      fromController.text = toController.text;
      toController.text = temp;
    });
  }

  void searchBuses() {
    if (fromController.text.trim().isEmpty ||
        toController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter starting and destination locations",
          ),
        ),
      );
      return;
    }

    if (fromController.text.trim().toLowerCase() ==
        toController.text.trim().toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Starting point and destination cannot be the same",
          ),
        ),
      );
      return;
    }

    // TODO: Connect the bus search API.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Bus search will be connected next"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              Text(
                "Hello, ${widget.passengerName}!",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                "Where would you like to go today?",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              // Bus search
              _buildSearchCard(context),

              const SizedBox(height: 32),

              // Quick access heading
              Text(
                "Quick Access",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              LayoutBuilder(
                builder: (context, constraints) {
                  final count = constraints.maxWidth >= 650 ? 3 : 2;

                  return GridView.count(
                    crossAxisCount: count,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: count == 3 ? 1.8 : 1.45,
                    children: [
                      _quickAccessCard(
                        context,
                        Icons.confirmation_number_outlined,
                        "My Bookings",
                        "View your bookings",
                      ),
                      _quickAccessCard(
                        context,
                        Icons.location_on_outlined,
                        "Track Bus",
                        "Follow your journey",
                      ),
                      _quickAccessCard(
                        context,
                        Icons.receipt_long_outlined,
                        "My Tickets",
                        "View your tickets",
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),

              // WayGO information
              Text(
                "Travel with WayGO",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              _buildTravelCard(context),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.search,
                    color: colors.onPrimary,
                  ),
                ),

                const SizedBox(width: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Find Your Bus",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Search for your next journey",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 25),

            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return Row(
                    children: [
                      Expanded(
                        child: _locationField(
                          controller: fromController,
                          label: "From",
                          hint: "Starting bus stand",
                          icon: Icons.trip_origin,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        child: _swapButton(context),
                      ),

                      Expanded(
                        child: _locationField(
                          controller: toController,
                          label: "To",
                          hint: "Destination bus stand",
                          icon: Icons.location_on_outlined,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    _locationField(
                      controller: fromController,
                      label: "From",
                      hint: "Starting bus stand",
                      icon: Icons.trip_origin,
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: _swapButton(context),
                    ),

                    _locationField(
                      controller: toController,
                      label: "To",
                      hint: "Destination bus stand",
                      icon: Icons.location_on_outlined,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 18),

            // Date selector
            InkWell(
              onTap: selectDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Journey Date",
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                  suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
                ),
                child: Text(
                  "${selectedDate.day.toString().padLeft(2, '0')}/"
                      "${selectedDate.month.toString().padLeft(2, '0')}/"
                      "${selectedDate.year}",
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Search button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: searchBuses,
                icon: const Icon(Icons.search),
                label: const Text(
                  "Search Buses",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _swapButton(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: swapLocations,
      tooltip: "Swap locations",
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerHighest,
        foregroundColor: colors.onSurface,
      ),
      icon: const Icon(Icons.swap_horiz_rounded),
    );
  }

  Widget _locationField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget _quickAccessCard(
      BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                size: 23,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTravelCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: colors.onPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.directions_bus_rounded,
              size: 30,
              color: colors.onPrimary,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            "Your journey, made easier.",
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.onPrimary,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Find buses, reserve seats and track your journey "
                "with WayGO. Everything you need for a smoother "
                "travel experience.",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onPrimary.withValues(alpha: 0.78),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}