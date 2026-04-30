import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:plain_text_online/l10n/app_localizations.dart';
import 'core/di/providers.dart';
import 'core/theme/app_theme.dart';
import 'features/notes/presentation/pages/notes_page.dart';
import 'features/pin/presentation/pages/pin_entry_page.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';
import 'core/security/pin_service.dart';

/// Global key for the navigator so we can push from anywhere.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('FlutterError: ${details.exceptionAsString()}');
      debugPrintStack(stackTrace: details.stack);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('UnhandledError: $error');
      debugPrintStack(stackTrace: stack);
    }
    return true;
  };

  // Initialize services
  final container = ProviderContainer();
  final encryptionService = container.read(encryptionServiceProvider);
  await encryptionService.init();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const EncryptedNotesApp(),
    ),
  );
}

class EncryptedNotesApp extends ConsumerWidget {
  const EncryptedNotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,

      // Theme
      themeMode: settings.themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),

      // Localization
      locale: settings.locale,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('es'), // Spanish
        Locale('zh'), // Simplified Chinese
      ],

      home: const _LockableHome(),
    );
  }
}

/// Root widget that decides whether to show the PIN lock screen
/// or the main NotesPage, depending on whether a PIN is set and verified.
class _LockableHome extends ConsumerStatefulWidget {
  const _LockableHome();

  @override
  ConsumerState<_LockableHome> createState() => _LockableHomeState();
}

class _LockableHomeState extends ConsumerState<_LockableHome>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Lock the app when it goes to background
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(pinControllerProvider.notifier).lock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pinState = ref.watch(pinControllerProvider);
    final isPinSetAsync = ref.watch(isPinSetProvider);

    return isPinSetAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(child: Text('${AppLocalizations.of(context)!.errorUnknown}: $error')),
      ),
      data: (pinSet) {
        if (!pinSet) {
          return const NotesPage();
        }

        if (pinState.isUnlocked) {
          if (pinState.activeSpace == PinSpace.shadow) {
            return const NotesPage(isShadowVault: true);
          }
          return const NotesPage();
        }

        return const PinEntryPage();
      },
    );
  }
}