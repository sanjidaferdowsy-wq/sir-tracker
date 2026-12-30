import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/sir_store.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final SirStore store;

  const SettingsScreen({super.key, required this.store});

  Future<void> _confirmClearAll(BuildContext context) async {
    final s = store.s;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearAllData),
        content: Text(s.clearAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.highPriority),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await store.clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.clearedSnack)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = store.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Text(
            s.preferences,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                // Language selector
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.translate_rounded, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            s.language,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<bool>(
                          segments: [
                            ButtonSegment<bool>(
                              value: true,
                              label: Text(s.bangla),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              label: Text(s.english),
                            ),
                          ],
                          selected: {store.isBangla},
                          onSelectionChanged: (set) {
                            store.setLanguage(bangla: set.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                // Theme selector
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.palette_outlined, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            s.appearance,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              icon: const Icon(Icons.light_mode_outlined, size: 16),
                              label: Text(s.lightMode),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              icon: const Icon(Icons.dark_mode_outlined, size: 16),
                              label: Text(s.darkMode),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              icon: const Icon(Icons.settings_brightness_outlined, size: 16),
                              label: Text(s.systemMode),
                            ),
                          ],
                          selected: {store.themeMode},
                          onSelectionChanged: (set) {
                            store.setThemeMode(set.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Text(
            s.dataManagement,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.data_object_rounded, color: AppColors.primary),
                  title: Text(s.exportJson, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(s.exportJsonDesc, style: const TextStyle(fontSize: 12.5)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: store.exportJson()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.copiedSnack)),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.restore_rounded, color: AppColors.secondary),
                  title: Text(s.loadDemoData, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(s.loadDemoDataDesc, style: const TextStyle(fontSize: 12.5)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await store.restoreDemoData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.demoRestoredSnack)),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded, color: AppColors.highPriority),
                  title: Text(
                    s.clearAllData,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.highPriority,
                    ),
                  ),
                  subtitle: Text(s.clearAllDataDesc, style: const TextStyle(fontSize: 12.5)),
                  onTap: () => _confirmClearAll(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Text(
            s.aboutApp,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: muted,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.appTitle,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.version,
                          style: TextStyle(fontSize: 12.5, color: muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.storageNote,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
