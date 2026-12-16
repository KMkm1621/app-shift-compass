import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/anmelden_screen.dart';
import '../features/berichte/berichte_screen.dart';
import '../features/entwicklung/entwickler_screen.dart';
import '../features/home/home_screen.dart';
import '../features/leitung/leitung_screen.dart';
import '../features/mitarbeiter/mitarbeiter_screen.dart';
import '../features/linien/linienuebersicht_screen.dart';
import '../features/maschinen/maschinen_screen.dart';
import '../features/mehr/mehr_screen.dart';
import '../features/nachrichten/nachrichten_screen.dart';
import '../features/schichtplan/schichtplan_screen.dart';
import '../features/statistik/statistik_screen.dart';
import '../features/stoerung/stoerung_melden_screen.dart';
import '../features/urlaub/urlaub_screen.dart';
import '../features/krank/krank_screen.dart';
import '../features/tour/erklaer_tour_screen.dart';
import '../features/zeit/zeiterfassung_screen.dart';
import '../motion/app_familiarity.dart';
import '../motion/app_motion.dart';
import '../providers/access_provider.dart';
import '../providers/tour_provider.dart';

import '../fluttergo_preview.dart';
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AccessState>(accessProvider, (_, _) {
    refresh.value++;
  });
  ref.listen<TourState>(tourProvider, (_, _) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    observers: [AppFamiliarity.newObserver()],
    refreshListenable: refresh,
    redirect: (context, state) {
      if (fgPreviewOpensScreen) return null;
      final access = ref.read(accessProvider);
      // Wait until local session is restored — otherwise a rebuild kicks you out.
      if (!access.hydrated) return null;
      final account = access.account;
      final loggingIn = state.matchedLocation == '/anmelden';
      if (account == null && !loggingIn) return '/anmelden';
      final onTour = state.matchedLocation == '/tour';
      if (account == null && onTour) return '/anmelden';
      if (account != null && loggingIn) {
        final tour = ref.read(tourProvider);
        final needsTour = tour.hydrated && !tour.doneFor(account.email);
        return needsTour ? '/tour' : '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/anmelden',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: AnmeldenScreen(
            invitePrefill: state.uri.queryParameters['invite'],
          ),
        ),
      ),
      GoRoute(
        path: '/tour',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const ErklaerTourScreen(),
        ),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/zeit',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const ZeiterfassungScreen(),
        ),
      ),
      GoRoute(
        path: '/maschinen',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const MaschinenScreen(),
        ),
      ),
      GoRoute(
        path: '/berichte',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const BerichteScreen(),
        ),
      ),
      GoRoute(
        path: '/einstellungen',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const MehrScreen(),
        ),
      ),
      GoRoute(
        path: '/schichtplan',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const SchichtplanScreen(),
        ),
      ),
      GoRoute(
        path: '/stoerung',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const StoerungMeldenScreen(),
        ),
      ),
      GoRoute(
        path: '/linien',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const LinienuebersichtScreen(),
        ),
      ),
      GoRoute(
        path: '/statistik',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const StatistikScreen(),
        ),
      ),
      GoRoute(
        path: '/nachrichten',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const NachrichtenScreen(),
        ),
      ),
      GoRoute(
        path: '/leitung',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const LeitungScreen(),
        ),
      ),
      GoRoute(
        path: '/mitarbeiter',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const MitarbeiterScreen(),
        ),
      ),
      GoRoute(
        path: '/entwicklung',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const EntwicklerScreen(),
        ),
      ),
      GoRoute(
        path: '/urlaub',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const UrlaubScreen(),
        ),
      ),
      GoRoute(
        path: '/krank',
        pageBuilder: (context, state) => AppMotion.page(
          state: state,
          child: const KrankScreen(),
        ),
      ),
    ],
  );
});
