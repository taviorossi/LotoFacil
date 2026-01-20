import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// Widget para exibir estados vazios com ilustração e mensagens amigáveis
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showIllustration;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.showIllustration = true,
  });

  /// Estado vazio para quando não há jogos gerados
  factory EmptyState.noGames({
    required BuildContext context,
    VoidCallback? onGenerateGame,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.casino_outlined,
      title: l10n.noGames,
      subtitle: l10n.emptyStateNoGamesSubtitle,
      actionLabel: l10n.generateGame,
      onAction: onGenerateGame,
    );
  }

  /// Estado vazio para quando não há resultados de busca
  factory EmptyState.noSearchResults({
    required BuildContext context,
    VoidCallback? onClearSearch,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.search_off,
      title: l10n.emptyStateNoSearchResults,
      subtitle: l10n.emptyStateNoSearchResultsSubtitle,
      actionLabel: l10n.emptyStateClearFilters,
      onAction: onClearSearch,
    );
  }

  /// Estado vazio para quando não há dados históricos
  factory EmptyState.noData({
    required BuildContext context,
    VoidCallback? onRefresh,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.analytics_outlined,
      title: l10n.emptyStateNoData,
      subtitle: l10n.emptyStateNoDataSubtitle,
      actionLabel: l10n.tryAgain,
      onAction: onRefresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ilustração com gradiente e animação sutil
            if (showIllustration)
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary.withValues(alpha: 0.1),
                      theme.colorScheme.secondary.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                child: Icon(
                  icon,
                  size: 64,
                  color: theme.colorScheme.primary.withValues(alpha: 0.6),
                ),
              )
            else
              Icon(
                icon,
                size: 64,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),

            const SizedBox(height: 24),

            // Título
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.87),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Subtítulo
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  height: 1.5,
                ),
              ),
            ],

            // Botão de ação
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_circle_outline, size: 20),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
