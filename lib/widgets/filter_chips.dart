import 'package:flutter/material.dart';

/// Filter chip widget for game filtering
class FilterChips extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  const FilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      {'value': 'all', 'label': 'Todos'},
      {'value': 'checked', 'label': 'Conferidos'},
      {'value': 'unchecked', 'label': 'Não Conferidos'},
      {'value': 'wins', 'label': 'Vitórias'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: filters.map((filter) {
          final isSelected = selectedFilter == filter['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter['label']!),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onFilterChanged(filter['value']!);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
