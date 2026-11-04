import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../providers/notification_provider.dart';
import '../services/haptic_service.dart';
import '../l10n/app_localizations.dart';
import '../widgets/design/loto_snack_bar.dart';

/// Runs a notification toggle and, when Android denied the permission it
/// needs, tells the user where to allow it.
Future<void> applyNotificationToggle(BuildContext context, Future<bool> toggle) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).notificationsPermissionDenied;
  if (!await toggle) {
    messenger.showSnackBar(LotoSnackBar(content: Text(message)));
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = theme.colorScheme.onSurface;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
        children: [
          _buildSectionHeader(context, l10n.general),
          const SizedBox(height: 8),
          Card(
            child: ValueListenableBuilder<bool>(
              valueListenable: HapticService.enabledListenable,
              builder: (context, hapticEnabled, _) => SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              secondary: _iconBubble(Icons.vibration, iconColor),
              title: Text(
                l10n.hapticFeedback,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              subtitle: Text(
                l10n.hapticFeedbackDescription,
                style: theme.textTheme.bodySmall,
              ),
              value: hapticEnabled,
              onChanged: (value) {
                HapticService.selectionClick();
                HapticService.setEnabled(value);
              },
            ),
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, l10n.notifications),
          const SizedBox(height: 8),
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      secondary: _iconBubble(Icons.notifications, iconColor),
                      title: Text(
                        l10n.notifications,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        l10n.notificationsDescription,
                        style: theme.textTheme.bodySmall,
                      ),
                      value: notificationProvider.enabled,
                      onChanged: (value) {
                        HapticService.selectionClick();
                        applyNotificationToggle(context, notificationProvider.setEnabled(value));
                      },
                    ),
                    if (notificationProvider.enabled) ...[
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        secondary: _iconBubble(Icons.event_available, iconColor),
                        title: Text(
                          l10n.contestReminders,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          l10n.contestRemindersDescription,
                          style: theme.textTheme.bodySmall,
                        ),
                        value: notificationProvider.reminderEnabled,
                        onChanged: (value) {
                          HapticService.selectionClick();
                          applyNotificationToggle(context, notificationProvider.setReminderEnabled(value));
                        },
                      ),
                      if (notificationProvider.reminderEnabled)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: const SizedBox(width: 48),
                          title: Text(
                            l10n.reminderTime,
                            style: theme.textTheme.bodyMedium?.copyWith(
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
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        secondary: _iconBubble(Icons.new_releases, iconColor),
                        title: Text(
                          l10n.newResults,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          l10n.newResultsDescription,
                          style: theme.textTheme.bodySmall,
                        ),
                        value: notificationProvider.newResultEnabled,
                        onChanged: (value) {
                          HapticService.selectionClick();
                          applyNotificationToggle(context, notificationProvider.setNewResultEnabled(value));
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        secondary: _iconBubble(Icons.emoji_events, iconColor),
                        title: Text(
                          l10n.prizeNotifications,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          l10n.prizeNotificationsDescription,
                          style: theme.textTheme.bodySmall,
                        ),
                        value: notificationProvider.prizeEnabled,
                        onChanged: (value) {
                          HapticService.selectionClick();
                          applyNotificationToggle(context, notificationProvider.setPrizeEnabled(value));
                        },
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, l10n.about),
          const SizedBox(height: 8),
          Card(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: _iconBubble(Icons.info_outline, iconColor, small: true),
                  title: Text(
                    'LotoGenius',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    l10n.appDescription,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: _iconBubble(
                    Icons.tag,
                    theme.colorScheme.onSurface,
                    small: true,
                  ),
                  title: Text(
                    l10n.version,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    _appVersion.isEmpty ? l10n.loading : _appVersion,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBubble(IconData icon, Color color, {bool small = false}) {
    return Container(
      padding: EdgeInsets.all(small ? 8 : 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(small ? 8 : 10),
      ),
      child: Icon(icon, color: color, size: small ? 20 : 24),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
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
    ).then((time) {
      if (time != null) {
        final minutes = time.hour * 60 + time.minute;
        notificationProvider.setReminderTime(minutes);
      }
    });
  }
}
