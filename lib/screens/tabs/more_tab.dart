import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../l10n/app_localizations.dart';
import '../settings_screen.dart';
import '../export_import_screen.dart';
import '../contest_selector_screen.dart';
import '../ml_performance_screen.dart';
import '../strategy_comparison_screen.dart';
import '../correlation_analysis_screen.dart';
import '../pattern_predictions_screen.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader(context, l10n?.actions ?? 'Ações'),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.settings,
          title: l10n?.settings ?? 'Configurações',
          subtitle: l10n?.settingsAndPreferences ?? 'Ajustes e preferências',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SettingsScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.import_export,
          title: l10n?.exportImport ?? 'Exportar/Importar',
          subtitle: l10n?.shareAndImportGames ?? 'Compartilhar e importar jogos',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ExportImportScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.list,
          title: l10n?.selectContest ?? 'Selecionar Concurso',
          subtitle: l10n?.chooseContestToCheck ?? 'Escolher concurso para conferir jogos',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ContestSelectorScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        _buildSectionHeader(context, l10n?.mlAnalytics ?? 'Machine Learning & Analytics'),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.analytics,
          title: l10n?.mlPerformance ?? 'Performance do ML',
          subtitle: l10n?.mlPerformanceDescription ?? 'Histórico e métricas de previsões',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MLPerformanceScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.compare_arrows,
          title: l10n?.strategyComparison ?? 'Comparação de Estratégias',
          subtitle: l10n?.strategyComparisonDescription ?? 'Análise de performance por estratégia',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const StrategyComparisonScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.link,
          title: l10n?.correlationAnalysis ?? 'Análise de Correlação',
          subtitle: l10n?.correlationAnalysisDescription ?? 'Correlações entre números',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CorrelationAnalysisScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildActionCard(
          context,
          icon: Icons.auto_awesome,
          title: l10n?.patternPredictions ?? 'Predições de Padrões',
          subtitle: l10n?.patternPredictionsDescription ?? 'Padrões previstos para próximos sorteios',
          onTap: () {
            HapticService.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PatternPredictionsScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerColor = isDark 
        ? Theme.of(context).colorScheme.secondary 
        : Theme.of(context).primaryColor;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: headerColor,
            ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark 
        ? Theme.of(context).colorScheme.secondary 
        : Theme.of(context).primaryColor;
    
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                )
              : null,
          trailing: Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            size: 24,
          ),
        ),
      ),
    );
  }
}
