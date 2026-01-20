import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../providers/theme_provider.dart';
import '../providers/notification_provider.dart';
import '../services/haptic_service.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _hapticEnabled = true;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark 
        ? Theme.of(context).colorScheme.secondary 
        : Theme.of(context).primaryColor;
    
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.settings ?? 'Configurações'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(context, l10n?.appearance ?? 'Aparência'),
          const SizedBox(height: 8),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.palette,
                      color: iconColor,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    l10n?.theme ?? 'Tema',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  subtitle: Text(
                    themeProvider.themeMode == ThemeMode.system
                        ? (l10n?.systemMode ?? 'Seguir sistema')
                        : themeProvider.themeMode == ThemeMode.dark
                            ? (l10n?.darkMode ?? 'Escuro')
                            : (l10n?.lightMode ?? 'Claro'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    size: 24,
                  ),
                  onTap: () {
                    HapticService.lightImpact();
                    _showThemeDialog(context, themeProvider);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              secondary: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.vibration,
                  color: iconColor,
                  size: 24,
                ),
              ),
              title: Text(
                l10n?.hapticFeedback ?? 'Feedback Háptico',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              subtitle: Text(
                l10n?.hapticFeedbackDescription ?? 'Vibração ao tocar elementos',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              value: _hapticEnabled,
              onChanged: (value) {
                HapticService.selectionClick();
                setState(() => _hapticEnabled = value);
              },
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, l10n?.notifications ?? 'Notificações'),
          const SizedBox(height: 8),
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      secondary: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.notifications,
                          color: iconColor,
                          size: 24,
                        ),
                      ),
                        title: Text(
                          l10n?.notifications ?? 'Notificações',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        subtitle: Text(
                          l10n?.notificationsDescription ?? 'Ativar todas as notificações',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      value: notificationProvider.enabled,
                      onChanged: (value) {
                        HapticService.selectionClick();
                        notificationProvider.setEnabled(value);
                      },
                    ),
                    if (notificationProvider.enabled) ...[
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        secondary: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.event_available,
                            color: iconColor,
                            size: 24,
                          ),
                        ),
                        title: Text(
                          l10n?.contestReminders ?? 'Lembretes de Sorteios',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        subtitle: Text(
                          l10n?.contestRemindersDescription ?? 'Notificar antes dos sorteios',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        value: notificationProvider.reminderEnabled,
                        onChanged: (value) {
                          HapticService.selectionClick();
                          notificationProvider.setReminderEnabled(value);
                        },
                      ),
                      if (notificationProvider.reminderEnabled) ...[
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: const SizedBox(width: 48),
                          title: Text(
                            l10n?.reminderTime ?? 'Horário do Lembrete',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          trailing: TextButton(
                            onPressed: () {
                              HapticService.lightImpact();
                              _showTimePicker(context, notificationProvider);
                            },
                            child: Text(
                              notificationProvider.getReminderTimeString(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        secondary: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.new_releases,
                            color: iconColor,
                            size: 24,
                          ),
                        ),
                        title: Text(
                          l10n?.newResults ?? 'Novos Resultados',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        subtitle: Text(
                          l10n?.newResultsDescription ?? 'Notificar quando houver novos resultados',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        value: notificationProvider.newResultEnabled,
                        onChanged: (value) {
                          HapticService.selectionClick();
                          notificationProvider.setNewResultEnabled(value);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        secondary: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.emoji_events,
                            color: iconColor,
                            size: 24,
                          ),
                        ),
                        title: Text(
                          l10n?.prizeNotifications ?? 'Jogos Premiados',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        subtitle: Text(
                          l10n?.prizeNotificationsDescription ?? 'Notificar quando seus jogos ganharem',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        value: notificationProvider.prizeEnabled,
                        onChanged: (value) {
                          HapticService.selectionClick();
                          notificationProvider.setPrizeEnabled(value);
                        },
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, l10n?.about ?? 'Sobre'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: iconColor,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    'LotoGenius',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    l10n?.appDescription ?? 'Gerador de jogos baseado em estatísticas',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.tag,
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    l10n?.version ?? 'Versão',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    _appVersion.isEmpty ? (l10n?.loading ?? 'Carregando...') : _appVersion,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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

  void _showThemeDialog(BuildContext context, ThemeProvider themeProvider) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.selectTheme ?? 'Selecionar Tema'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: Text(l10n?.lightMode ?? 'Claro'),
              value: ThemeMode.light,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: Text(l10n?.darkMode ?? 'Escuro'),
              value: ThemeMode.dark,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: Text(l10n?.systemMode ?? 'Seguir sistema'),
              value: ThemeMode.system,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTimePicker(BuildContext context, NotificationProvider notificationProvider) {
    final reminderTime = notificationProvider.reminderTime;
    final hour = reminderTime ~/ 60;
    final minute = reminderTime % 60;

    showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    ).then((time) {
      if (time != null) {
        final minutes = time.hour * 60 + time.minute;
        notificationProvider.setReminderTime(minutes);
      }
    });
  }
}
