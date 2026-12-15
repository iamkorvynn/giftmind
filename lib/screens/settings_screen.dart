import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/app_motion.dart';
import '../widgets/confirm_delete_dialog.dart';

/// App preferences: reminder toggle, lead-time picker, currency, local-only
/// storage notice, clear data, and version metadata matching Stitch Settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _toggleReminders(bool enabled) async {
    if (enabled) {
      await controller.requestNotificationPermissions();
    }
    await controller.updateSettings(
      controller.settings.copyWith(remindersEnabled: enabled),
    );
  }

  Future<void> _changeLeadDays(int? days) async {
    if (days == null) return;
    await controller.updateSettings(
      controller.settings.copyWith(reminderLeadDays: days),
    );
  }

  Future<void> _changeCurrency(String? symbol) async {
    if (symbol == null) return;
    await controller.updateSettings(
      controller.settings.copyWith(currencySymbol: symbol),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Clear all data?',
      message:
          'This permanently deletes all people, gift ideas, occasions, and scheduled reminders. This cannot be undone.',
      confirmLabel: 'Clear Everything',
    );
    if (!confirmed || !context.mounted) return;
    await controller.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local data cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;
        final textSecondary = AppColors.adaptiveTextSecondary(context);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    PhosphorIconsFill.gearSix,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('Settings'),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
            children: [
              StaggeredEntrance(
                index: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SettingsGroupHeader(
                      icon: PhosphorIconsFill.bellRinging,
                      iconColor: AppColors.secondary,
                      title: 'REMINDERS',
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          SwitchListTile(
                            key: const ValueKey('reminders_enabled_switch'),
                            secondary: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                PhosphorIconsRegular.bell,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                            ),
                            title: const Text(
                              'Occasion Reminders',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: const Text(
                              'Local notifications at 9:00 AM before birthdays & occasions',
                            ),
                            value: settings.remindersEnabled,
                            onChanged: _toggleReminders,
                          ),
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: DropdownButtonFormField<int>(
                              key: const ValueKey('lead_time_dropdown'),
                              initialValue: AppConstants.leadTimeOptionsDays
                                      .contains(settings.reminderLeadDays)
                                  ? settings.reminderLeadDays
                                  : AppConstants.defaultReminderLeadDays,
                              decoration: const InputDecoration(
                                labelText: 'Reminder lead time',
                                prefixIcon: Icon(
                                  PhosphorIconsRegular.calendarPlus,
                                  size: 20,
                                ),
                              ),
                              items: [
                                for (final days
                                    in AppConstants.leadTimeOptionsDays)
                                  DropdownMenuItem<int>(
                                    value: days,
                                    child: Text(
                                      AppConstants.leadTimeLabel(days),
                                    ),
                                  ),
                              ],
                              onChanged: settings.remindersEnabled
                                  ? _changeLeadDays
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SettingsGroupHeader(
                      icon: PhosphorIconsFill.palette,
                      iconColor: AppColors.primary,
                      title: 'PREFERENCES',
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('currency_dropdown'),
                          initialValue: AppConstants.supportedCurrencies
                                  .contains(settings.currencySymbol)
                              ? settings.currencySymbol
                              : AppConstants.defaultCurrencySymbol,
                          decoration: const InputDecoration(
                            labelText: 'Currency symbol',
                            prefixIcon: Icon(
                              PhosphorIconsRegular.currencyCircleDollar,
                              size: 20,
                            ),
                          ),
                          items: [
                            for (final symbol
                                in AppConstants.supportedCurrencies)
                              DropdownMenuItem<String>(
                                value: symbol,
                                child: Text(symbol),
                              ),
                          ],
                          onChanged: _changeCurrency,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SettingsGroupHeader(
                      icon: PhosphorIconsFill.database,
                      iconColor: AppColors.tertiary,
                      title: 'DATA & STORAGE',
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'All people, gift ideas, occasions, and budgets stay 100% local on your device.',
                              style: TextStyle(color: textSecondary, height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              key: const ValueKey('clear_all_data_button'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.warning,
                                side: const BorderSide(
                                  color: AppColors.warning,
                                ),
                              ),
                              onPressed: () => _confirmClearAll(context),
                              icon: const Icon(
                                PhosphorIconsRegular.trash,
                                size: 18,
                              ),
                              label: const Text('Clear All Data'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SettingsGroupHeader(
                      icon: PhosphorIconsFill.heart,
                      iconColor: AppColors.secondary,
                      title: 'ABOUT GIFTMIND',
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            PhosphorIconsFill.gift,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        title: const Text(
                          'Version',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text('v1.1.0'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.adaptiveSurfaceLow(context),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Local-first',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsGroupHeader extends StatelessWidget {
  const _SettingsGroupHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
  });

  final IconData icon;
  final Color iconColor;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 7),
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: AppColors.adaptiveTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}
