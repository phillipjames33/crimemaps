import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/camera_radar/presentation/camera_radar_controller.dart';
import '../../features/camera_radar/presentation/camera_radar_screen.dart';
import '../../features/camera_radar/presentation/widgets/camera_alert_banner.dart';
import '../../features/community/presentation/live_pins_community_screen.dart';
import '../../features/compliance/presentation/dmca_report_dialog.dart';
import '../../features/compliance/presentation/mugshot_removal_sheet.dart';
import '../../features/creator_portal/presentation/creator_portal_screen.dart';
import '../../features/geo_radio/domain/track_model.dart';
import '../../features/geo_radio/presentation/geo_radio_controller.dart';
import '../../features/geo_radio/presentation/geo_radio_screen.dart';
import '../../features/geo_radio/presentation/widgets/persistent_mini_player.dart';
import '../../features/incidents/domain/incident_model.dart';
import '../../features/incidents/presentation/incident_providers.dart';
import '../../features/map/domain/navigation_route_model.dart';
import '../../features/map/presentation/crime_map_screen.dart';
import '../../features/map/presentation/map_controller.dart';
import '../../features/map/presentation/navigation_controller.dart';
import '../../features/memorials/domain/memorial_model.dart';
import '../../features/memorials/presentation/memorials_screen.dart';
import '../../features/monetization/presentation/ad_service.dart';
import '../../features/monetization/presentation/monetization_controller.dart';
import '../../features/monetization/presentation/paywall_screen.dart';
import '../../features/roots_streams/presentation/roots_streams_screen.dart';
import '../theme/app_theme.dart';

part 'app_router.g.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'rootNavigator',
);

/// Opens the 100% free Record Removal / Expungement sheet for an incident.
/// Strictly suppresses all full-screen ads while the sheet is open.
Future<void> openFreeOffenderRemovalSheet(
  BuildContext context,
  WidgetRef ref,
  Incident incident,
) async {
  AdService.setFreeRemovalSheetOpen(true);
  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return MugshotRemovalSheet(
          incidentId: incident.id,
          offenderName: incident.allegedOffender?.name,
          onRedacted: () {
            unawaited(
              ref
                  .read(incidentRepositoryProvider)
                  .markOffenderRedacted(incident.id)
                  .then((_) => ref.invalidate(scopedIncidentsProvider)),
            );
          },
        );
      },
    );
  } finally {
    AdService.setFreeRemovalSheetOpen(false);
  }
}

/// Opens the one-click DMCA Safe Harbor copyright infringement dialog and
/// immediately hides the flagged track from the Indie Stream/Podcast queue.
Future<void> openDmcaReportDialog(
  BuildContext context,
  WidgetRef ref,
  IndieTrack track,
) async {
  await showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return DmcaReportDialog(
        trackId: track.id,
        trackTitle: track.title,
        onFlagged: () {
          unawaited(
            ref.read(geoRadioControllerProvider.notifier).flagDmca(track.id),
          );
        },
      );
    },
  );
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/map',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return _CrimeMapsShellScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/live-pins',
                name: 'live_pins',
                builder: (BuildContext context, GoRouterState state) {
                  return const LivePinsCommunityScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/memorials',
                name: 'memorials',
                builder: (BuildContext context, GoRouterState state) {
                  return const _MemorialsBranchView();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/map',
                name: 'map',
                builder: (BuildContext context, GoRouterState state) {
                  return const _MapBranchView();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/radio',
                name: 'radio',
                builder: (BuildContext context, GoRouterState state) {
                  return const _RadioBranchView();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/radar',
                name: 'radar',
                builder: (BuildContext context, GoRouterState state) {
                  return const CameraRadarScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/pro',
                name: 'pro',
                builder: (BuildContext context, GoRouterState state) {
                  return const PaywallScreen();
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/creator',
        name: 'creator',
        builder: (BuildContext context, GoRouterState state) {
          final qp = state.uri.queryParameters;
          return _CreatorBranchView(
            initialMentorMbid: qp['mentorMbid'],
            initialMentorName: qp['mentorName'],
            initialCity: qp['city'],
            initialState: qp['state'],
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/roots',
        name: 'roots',
        builder: (BuildContext context, GoRouterState state) {
          return _RootsBranchView(
            initialCitySlug: state.uri.queryParameters['city'],
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/roots/a/:mbid',
        name: 'roots_artist',
        builder: (BuildContext context, GoRouterState state) {
          return _RootsBranchView(
            initialArtistMbid: state.pathParameters['mbid'],
            initialCitySlug: state.uri.queryParameters['city'],
          );
        },
      ),
    ],
  );
}

class _CrimeMapsShellScaffold extends ConsumerStatefulWidget {
  const _CrimeMapsShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_CrimeMapsShellScaffold> createState() =>
      _CrimeMapsShellScaffoldState();
}

class _CrimeMapsShellScaffoldState
    extends ConsumerState<_CrimeMapsShellScaffold>
    with WidgetsBindingObserver {
  // Branch 5 is `/pro` (PaywallScreen) — never interrupt Pro checkout with ads.
  static const int _proBranchIndex = 5;
  int _lastBranchIndex = 2; // Initial location is `/map` (branch index 2).

  @override
  void initState() {
    super.initState();
    _lastBranchIndex = widget.navigationShell.currentIndex;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_preloadFreeTierAds());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get _isPro =>
      ref.read(monetizationControllerProvider).valueOrNull?.isPro ?? false;

  bool get _isNavigating {
    final NavigationStatus navStatus =
        ref.read(navigationControllerProvider).status;
    return navStatus == NavigationStatus.navigating ||
        navStatus == NavigationStatus.preview;
  }

  Future<void> _preloadFreeTierAds() async {
    if (_isPro) return;
    await AdService.preloadAppOpenAd(isPro: false);
    await AdService.preloadInterstitialAd(isPro: false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        AdService.maybeShowAppOpenAd(
          isPro: _isPro,
          isNavigating: _isNavigating,
        ),
      );
    }
  }

  @override
  void didUpdateWidget(covariant _CrimeMapsShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final int nextIndex = widget.navigationShell.currentIndex;
    if (nextIndex != _lastBranchIndex) {
      _lastBranchIndex = nextIndex;
      unawaited(
        AdService.maybeShowTransitionInterstitial(
          isPro: _isPro,
          isNavigating: _isNavigating,
          isPaywallRoute: nextIndex == _proBranchIndex,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sync active map city/ZIP into the Indie Stream/Podcast queue whenever the user
    // jumps to another city on the map (using ref.listen, never side effects in build).
    ref.listen<({String slug, String name, String zip})>(
      mapControllerProvider.select(
        (s) => (
          slug: s.activeCitySlug,
          name: s.activeCityName,
          zip: s.activeZipCode,
        ),
      ),
      (previous, next) {
        if (previous?.slug != next.slug || previous?.zip != next.zip) {
          unawaited(
            ref.read(geoRadioControllerProvider.notifier).setCity(
                  GeoRadioCity(
                    slug: next.slug,
                    label: next.name,
                    zipCode: next.zip,
                  ),
                ),
          );
        }
      },
    );

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: PersistentMiniPlayer(
        hideWhenIdle: true,
        onReportDmca: (IndieTrack track) {
          unawaited(openDmcaReportDialog(context, ref, track));
        },
      ),
    );
  }
}

class _MemorialsBranchView extends ConsumerWidget {
  const _MemorialsBranchView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MemorialsScreen(
      onOpenLiveMap: () => context.go('/map'),
      onJumpToMap: (HipHopMemorial memorial) {
        ref.read(mapControllerProvider.notifier).jumpToLocation(
              latitude: memorial.latitude,
              longitude: memorial.longitude,
              citySlug: memorial.citySlug,
              cityName: memorial.cityName,
              stateCode: memorial.stateCode,
            );
        context.go('/map');
      },
      onUpgradeToPro: () => context.go('/pro'),
    );
  }
}

class _MapBranchView extends ConsumerWidget {
  const _MapBranchView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final densityCells = ref.watch(
      cameraRadarControllerProvider.select((s) => s.densityCells),
    );

    // Omit `cameras:` so CrimeMapScreen streams live city/state civic cameras
    // via `camerasForMapViewportProvider` (limit 150, zero GPS polling), while
    // `CameraRadarController` independently drives local GPS proximity notices.
    return CrimeMapScreen(
      densityCells: densityCells,
      topBanner: const CameraAlertBannerHost(),
      onRequestOffenderRemoval: (Incident incident) {
        unawaited(openFreeOffenderRemovalSheet(context, ref, incident));
      },
      onUpgradeToPro: () => context.go('/pro'),
    );
  }
}

class _RadioBranchView extends ConsumerWidget {
  const _RadioBranchView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GeoRadioScreen(
      onOpenCreatorPortal: () => context.push('/creator'),
      onReportDmca: (IndieTrack track) {
        unawaited(openDmcaReportDialog(context, ref, track));
      },
    );
  }
}

class _CreatorBranchView extends ConsumerWidget {
  const _CreatorBranchView({
    this.initialMentorMbid,
    this.initialMentorName,
    this.initialCity,
    this.initialState,
  });

  final String? initialMentorMbid;
  final String? initialMentorName;
  final String? initialCity;
  final String? initialState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CreatorPortalScreen(
      initialMentorMbid: initialMentorMbid,
      initialMentorName: initialMentorName,
      initialCity: initialCity,
      initialState: initialState,
      onTrackPublished: (IndieTrack track) {
        unawaited(
          ref.read(geoRadioControllerProvider.notifier).addPublishedTrack(track),
        );
      },
      onTrackBoosted: (String trackId, String targetZip, DateTime boostedUntil) {
        unawaited(
          ref.read(geoRadioControllerProvider.notifier).applyBoost(
                trackId: trackId,
                targetZip: targetZip,
                boostedUntil: boostedUntil,
              ),
        );
      },
    );
  }
}

class _RootsBranchView extends ConsumerWidget {
  const _RootsBranchView({
    this.initialArtistMbid,
    this.initialCitySlug,
  });

  final String? initialArtistMbid;
  final String? initialCitySlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RootsStreamsScreen(
      initialArtistMbid: initialArtistMbid,
      initialCitySlug: initialCitySlug,
      onViewCityOnMap: (
        String citySlug,
        String cityName,
        String stateCode,
        double lat,
        double lng,
      ) {
        ref.read(mapControllerProvider.notifier).jumpToLocation(
              latitude: lat,
              longitude: lng,
              citySlug: citySlug,
              cityName: cityName,
              stateCode: stateCode,
            );
        context.go('/map');
      },
      onClaimLineage: (
        String mentorMbid,
        String mentorName,
        String cityName,
        String stateCode,
      ) {
        final uri = Uri(
          path: '/creator',
          queryParameters: <String, String>{
            'mentorMbid': mentorMbid,
            'mentorName': mentorName,
            if (cityName.trim().isNotEmpty) 'city': cityName.trim(),
            if (stateCode.trim().isNotEmpty) 'state': stateCode.trim(),
          },
        );
        unawaited(context.push(uri.toString()));
      },
      onOpenMemorial: (String memorialId) {
        context.go('/memorials');
      },
    );
  }
}
