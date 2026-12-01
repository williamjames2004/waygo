
import 'package:flutter/material.dart';

import '../models/track_busstand_model.dart';

class BusStandSearchField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final List<TrackBusStandModel> busStands;
  final TrackBusStandModel? selectedBusStand;
  final String? excludedBusStandId;
  final ValueChanged<String> onChanged;
  final ValueChanged<TrackBusStandModel> onSelected;

  const BusStandSearchField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.busStands,
    required this.selectedBusStand,
    this.excludedBusStandId,
    required this.onChanged,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final query = controller.text.trim().toLowerCase();

    final suggestions = selectedBusStand != null || query.isEmpty
        ? <TrackBusStandModel>[]
        : busStands.where((stand) {
      final matchesName =
      stand.busstandName.toLowerCase().contains(query);

      final isNotExcluded =
          stand.busstandId != excludedBusStandId;

      return matchesName && isNotExcluded;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.location_on_outlined),
            suffixIcon: selectedBusStand != null
                ? IconButton(
              tooltip: 'Clear selection',
              icon: const Icon(Icons.close),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            )
                : const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).dividerColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1.5,
              ),
            ),
          ),
        ),

        if (selectedBusStand != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                size: 15,
                color: Colors.green,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Selected: ${selectedBusStand!.busstandId}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
        ],

        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(
                color: Theme.of(context).dividerColor,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final stand = suggestions[index];

                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.directions_bus_outlined),
                  title: Text(stand.busstandName),
                  subtitle: Text(stand.busstandId),
                  onTap: () => onSelected(stand),
                );
              },
            ),
          ),
        ] else if (query.isNotEmpty &&
            selectedBusStand == null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'No matching bus stands found',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}