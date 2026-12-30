import 'package:flutter/foundation.dart'
    show kIsWeb, LicenseRegistry, LicenseEntryWithLineBreaks;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:medcin_app/config/env_config.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/core/storage/intro_storage.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/l10n/app_localizations.dart';
import 'package:medcin_app/data/services/chat_service.dart';
import 'package:medcin_app/presentation/providers/app_providers.dart';
import 'package:medcin_app/presentation/providers/auth_provider.dart';
import 'package:medcin_app/presentation/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Nassreddin — fonts are bundled under assets/google_fonts; never go online
  // for them, and credit the OFL in the licence page as the package asks.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final f in ['Fredoka', 'Nunito']) {
      final txt = await rootBundle.loadString('assets/google_fonts/OFL-$f.txt');
      yield LicenseEntryWithLineBreaks(['google_fonts', f], txt);
    }
  });
  await EnvConfig.load();
  // Nassreddin — read before runApp so the home screen can decide synchronously
  // whether the first-launch guide is owed.
  await IntroStorage.load();
  // Nassreddin — saved language (fr/ar), so the first frame is already in the
  // right language and direction.
  await LocaleController.instance.load();
  if (!kIsWeb) {
    await OneSignal.initialize(EnvConfig.oneSignalAppId);
    // Nassreddin — no system prompt on first launch (Dec 2026): the
    // notification permission is asked once after sign-in (AuthProvider),
    // camera and microphone only when a call or live is joined (RoomWebview).
  }
  ApiService.setSessionExpiredHandler(() async {
    ChatService.instance.dispose();
    await AuthProvider.instance.forceLogout();
  });
  runApp(const FamilyHealthApp());
}

class FamilyHealthApp extends StatefulWidget {
  const FamilyHealthApp({super.key});

  @override
  State<FamilyHealthApp> createState() => _FamilyHealthAppState();
}

class _FamilyHealthAppState extends State<FamilyHealthApp>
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
    ApiService.isAppActive = state == AppLifecycleState.resumed;
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return AppProviders(
          // Nassreddin — rebuilds the app when the language switch is used;
          // locale `ar` turns every screen right-to-left.
          child: ListenableBuilder(
            listenable: LocaleController.instance,
            builder: (context, _) => MaterialApp.router(
              title: 'Dr. imane',
              debugShowCheckedModeBanner: false,
              // Nassreddin — the parent app is light; AppTheme.dark() stays
              // available for the doctor screens, which scope it themselves.
              theme: AppTheme.light(),
              routerConfig: appRouter,
              locale: LocaleController.instance.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              // Includes the Material, Widgets and Cupertino delegates.
              localizationsDelegates: AppLocalizations.localizationsDelegates,
            ),
          ),
        );
      },
    );
  }
}
