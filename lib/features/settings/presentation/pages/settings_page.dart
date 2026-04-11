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
          RadioListTile<ThemeMode>(
            title: Text(l10n.lightMode),
            value: ThemeMode.light,
            groupValue: settings.themeMode,
            onChanged: (mode) => ref.read(settingsControllerProvider.notifier).setThemeMode(mode!),
          ),
          RadioListTile<ThemeMode>(
            title: Text(l10n.darkMode),
            value: ThemeMode.dark,
            groupValue: settings.themeMode,
            onChanged: (mode) => ref.read(settingsControllerProvider.notifier).setThemeMode(mode!),
          ),
          RadioListTile<ThemeMode>(
            title: Text(l10n.systemMode),
            value: ThemeMode.system,
            groupValue: settings.themeMode,
            onChanged: (mode) => ref.read(settingsControllerProvider.notifier).setThemeMode(mode!),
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
