import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';
import '../controllers/settings_controller.dart';
import '../../../privacy/presentation/pages/privacy_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(title: l10n.darkMode),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.lightMode),
                  icon: const Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.darkMode),
                  icon: const Icon(Icons.dark_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.systemMode),
                  icon: const Icon(Icons.settings_brightness),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selected) {
                ref.read(settingsControllerProvider.notifier).setThemeMode(selected.first);
              },
            ),
          ),
          const Divider(),
          _SectionHeader(title: l10n.language),
          ListTile(
            title: Text(l10n.english),
            leading: const Text('🇺🇸'),
            trailing: settings.locale?.languageCode == 'en' ? const Icon(Icons.check) : null,
            onTap: () => ref.read(settingsControllerProvider.notifier).setLocale(const Locale('en')),
          ),
          ListTile(
            title: Text(l10n.spanish),
            leading: const Text('🇪🇸'),
            trailing: settings.locale?.languageCode == 'es' ? const Icon(Icons.check) : null,
            onTap: () => ref.read(settingsControllerProvider.notifier).setLocale(const Locale('es')),
          ),
          ListTile(
            title: Text(l10n.chinese),
            leading: const Text('🇨🇳'),
            trailing: settings.locale?.languageCode == 'zh' ? const Icon(Icons.check) : null,
            onTap: () => ref.read(settingsControllerProvider.notifier).setLocale(const Locale('zh')),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.privacyPolicy),
            leading: const Icon(Icons.privacy_tip_outlined),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}