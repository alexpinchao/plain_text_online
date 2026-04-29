import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';
import 'package:plain_text_online/features/pin/presentation/pages/pin_entry_page.dart';
import 'package:plain_text_online/core/di/providers.dart';
import '../controllers/settings_controller.dart';
import '../../../privacy/presentation/pages/privacy_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final isPinSetAsync = ref.watch(isPinSetProvider);
    final isShadowPinSetAsync = ref.watch(isShadowPinSetProvider);
    final pinService = ref.read(pinServiceProvider);
    final pinController = ref.read(pinControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Theme ──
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

          // ── Language ──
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

          // ── App Lock ──
          _SectionHeader(title: l10n.appLock),
          isPinSetAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            error: (_, __) => ListTile(title: Text(l10n.errorUnknown)),
            data: (pinEnabled) => Column(
              children: [
                SwitchListTile(
                  title: Text(pinEnabled ? l10n.pinEnabled : l10n.pinDisabled),
                  subtitle: Text(pinEnabled ? l10n.changePin : l10n.setPin),
                  value: pinEnabled,
                  onChanged: (value) async {
                    if (value) {
                      // Enable PIN: navigate to setup
                      pinController.goToSetup();
                      if (context.mounted) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PinEntryPage(),
                          ),
                        );
                        // Invalidate so the switch refreshes
                        ref.invalidate(isPinSetProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.pinSetupSuccess)),
                          );
                        }
                      }
                    } else {
                      // Disable PIN: remove immediately
                      await pinService.removePin();
                      ref.invalidate(isPinSetProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.pinDisabled)),
                        );
                      }
                    }
                  },
                ),
                if (pinEnabled) ...[
                  ListTile(
                    title: Text(l10n.changePin),
                    leading: const Icon(Icons.lock_reset),
                    onTap: () async {
                      pinController.goToChange();
                      if (context.mounted) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PinEntryPage(),
                          ),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.pinChangeSuccess)),
                          );
                        }
                      }
                    },
                  ),
                  ListTile(
                    title: Text(l10n.removePin),
                    leading: const Icon(Icons.lock_open, color: Colors.red),
                    onTap: () async {
                      await pinService.removePin();
                      ref.invalidate(isPinSetProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.pinDisabled)),
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const Divider(),

          // ── Shadow Vault ──
          _SectionHeader(title: l10n.shadowVault),
          isShadowPinSetAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            error: (_, __) => ListTile(title: Text(l10n.errorUnknown)),
            data: (shadowEnabled) => Column(
              children: [
                SwitchListTile(
                  title: Text(shadowEnabled ? l10n.shadowVaultEnabled : l10n.shadowVaultDisabled),
                  subtitle: Text(shadowEnabled ? l10n.changePin : l10n.enableShadowVault),
                  value: shadowEnabled,
                  onChanged: (value) async {
                    if (value) {
                      // Enable Shadow Vault: navigate to setup (shadow mode)
                      pinController.goToSetup();
                      if (context.mounted) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PinEntryPage(isShadowPin: true),
                          ),
                        );
                        ref.invalidate(isShadowPinSetProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.shadowVaultSetupSuccess)),
                          );
                        }
                      }
                    } else {
                      // Disable Shadow Vault
                      await pinController.removeShadowPin();
                      ref.invalidate(isShadowPinSetProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.shadowVaultRemoved)),
                        );
                      }
                    }
                  },
                ),
                if (shadowEnabled) ...[
                  ListTile(
                    title: Text(l10n.changePin),
                    leading: const Icon(Icons.lock_reset),
                    onTap: () async {
                      pinController.goToChange();
                      if (context.mounted) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PinEntryPage(isShadowPin: true),
                          ),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.shadowVaultChangeSuccess)),
                          );
                        }
                      }
                    },
                  ),
                  ListTile(
                    title: Text(l10n.disableShadowVault),
                    leading: const Icon(Icons.lock_open, color: Colors.red),
                    onTap: () async {
                      await pinController.removeShadowPin();
                      ref.invalidate(isShadowPinSetProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.shadowVaultRemoved)),
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const Divider(),

          // ── Privacy ──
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