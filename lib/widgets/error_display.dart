import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// Widget para exibir erros com mensagens amigáveis e botão de retry
class ErrorDisplay extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData? icon;
  final String? retryLabel;

  const ErrorDisplay({
    super.key,
    required this.message,
    this.onRetry,
    this.icon,
    this.retryLabel,
  });

  /// Factory para erro de conexão
  factory ErrorDisplay.connectionError({
    required BuildContext context,
    VoidCallback? onRetry,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return ErrorDisplay(
      message: l10n.noConnection,
      icon: Icons.wifi_off,
      onRetry: onRetry,
      retryLabel: l10n.tryAgain,
    );
  }

  /// Factory para erro de timeout
  factory ErrorDisplay.timeoutError({
    required BuildContext context,
    VoidCallback? onRetry,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return ErrorDisplay(
      message: l10n.connectionTimeout,
      icon: Icons.timer_off,
      onRetry: onRetry,
      retryLabel: l10n.tryAgain,
    );
  }

  /// Factory para erro genérico de carregamento
  factory ErrorDisplay.loadingError({
    required BuildContext context,
    VoidCallback? onRetry,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return ErrorDisplay(
      message: l10n.errorLoadingData,
      icon: Icons.error_outline,
      onRetry: onRetry,
      retryLabel: l10n.tryAgain,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ícone de erro com container destacado
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.errorContainer,
              ),
              child: Icon(
                icon ?? Icons.error_outline,
                size: 56,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),

            const SizedBox(height: 24),

            // Título de erro
            Semantics(
              header: true,
              child: Text(
                l10n?.error ?? 'Erro',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.87),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Mensagem de erro
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  height: 1.5,
                ),
              ),
            ),

            // Botão de retry
            if (onRetry != null) ...[
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 20),
                label: Text(retryLabel ?? l10n?.tryAgain ?? 'Tentar Novamente'),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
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
