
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 9),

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
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            )
                : const Icon(Icons.search_rounded),
          ),
        ),

        if (selectedBusStand != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 17,
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Selected: ${selectedBusStand!.busstandName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 5),
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                indent: 54,
                color: colors.outlineVariant,
              ),
              itemBuilder: (context, index) {
                final stand = suggestions[index];

                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 17,
                    backgroundColor: colors.surfaceContainerHighest,
                    child: Icon(
                      Icons.directions_bus_outlined,
                      size: 18,
                      color: colors.onSurface,
                    ),
                  ),
                  title: Text(
                    stand.busstandName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    stand.busstandId,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => onSelected(stand),
                );
              },
            ),
          ),
        ] else if (query.isNotEmpty && selectedBusStand == null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'No matching bus stands found',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
