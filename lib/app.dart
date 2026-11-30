import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/strings.dart';
import 'screens/clubs_screens.dart';
import 'screens/map_screen.dart';
import 'screens/onboarding.dart';
import 'screens/passport_screen.dart';
import 'screens/plans_screens.dart';
import 'screens/pulse_screen.dart';
import 'state/providers.dart';
import 'theme/tokens.dart';
import 'ui/widgets.dart';

class HallwayApp extends ConsumerWidget {
  const HallwayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    final signedIn = ref.watch(sessionProvider.select((s) => s.signedIn));
    return MaterialApp(
      title: 'Hallway',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(arabic: lang == Lang.ar),
      locale: Locale(lang.name),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: signedIn ? const HomeShell() : const WelcomeScreen(),
    );
  }
}

/// Five tabs: Pulse, Plans, Map, Clubs, Passport. Kept alive in an IndexedStack.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = ref.watch(tabProvider);
    return Scaffold(
      key: const Key('home'),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: i, children: const [PulseScreen(), PlansScreen(), MapScreen(), ClubsScreen(), PassportScreen()]),
      ),
      bottomNavigationBar: const HallwayTabBar(),
    );
  }
}
