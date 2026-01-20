import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/statistics_provider.dart';
import '../../widgets/skeleton_loader.dart';
import '../../widgets/pattern_library.dart';
import '../../widgets/empty_state.dart';

class StatisticsTab extends StatelessWidget {
  const StatisticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StatisticsProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const StatisticsSkeleton();
        }

        final stats = provider.getStatisticsSortedByFrequency();
        if (stats.isEmpty) {
          return EmptyState.noData(
            context: context,
            onRefresh: () => provider.loadStatistics(),
          );
        }

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width > 600
                    ? 600
                    : double.infinity,
              ),
              child: const PatternLibrary(),
            ),
          ),
        );
      },
    );
  }
}
