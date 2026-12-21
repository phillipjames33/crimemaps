import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/auth/presentation/auth_sheet.dart';
import '../../features/map/presentation/widgets/interest_onboarding_sheet.dart';
import '../config/compliance_constants.dart';
import '../theme/app_theme.dart';

/// Single navigation destination inside the [CrimeMapsNavDrawer].
class CrimeMapsNavDestination {
  const CrimeMapsNavDestination({
    required this.route,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.pushOnTop = false,
    this.isLive = false,
  });

  final String route;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color accent;

  /// Pushed above the shell (e.g. Creator Portal keeps its own back button).
  final bool pushOnTop;

  /// Renders a glowing live indicator badge for real-time community feeds.
  final bool isLive;
}

/// Sleek dark upper-left `☰` navigation drawer shared by the Live Crime Map
/// and every secondary screen (Live Pins, Memorials, Indie Stream/Podcast, Radar, Pro).
class CrimeMapsNavDrawer extends StatelessWidget {
  const CrimeMapsNavDrawer({super.key});

  static const List<CrimeMapsNavDestination> destinations =
      <CrimeMapsNavDestination>[
    CrimeMapsNavDestination(
      route: '/live-pins',
      label: 'Live Pins',
      subtitle: 'Real-time shared pins & threads',
      icon: Icons.forum_rounded,
      accent: AppTheme.accentCrimson,
      isLive: true,
    ),
    CrimeMapsNavDestination(
      route: '/map',
      label: 'Live Crime Map',
      subtitle: 'Incidents, mugshots & memorial pins',
      icon: Icons.map_rounded,
      accent: AppTheme.accentCyan,
    ),
    CrimeMapsNavDestination(
      route: '/memorials',
      label: 'Hip-Hop Memorials',
      subtitle: 'Coast-to-coast documented sites',
      icon: Icons.auto_stories_rounded,
      accent: AppTheme.accentAmber,
    ),
    CrimeMapsNavDestination(
      route: '/radio',
      label: 'Indie Stream/Podcast',
      subtitle: 'Local indie music & podcasts',
      icon: Icons.podcasts_rounded,
      accent: AppTheme.accentPurple,
    ),
    CrimeMapsNavDestination(
      route: '/roots',
      label: 'Roots & Streams (Family Tree)',
      subtitle: 'Hip-Hop legends, influences & sonic DNA',
      icon: Icons.account_tree_rounded,
      accent: AppTheme.accentCyan,
      pushOnTop: true,
    ),
    CrimeMapsNavDestination(
      route: '/creator',
      label: 'Creator Portal (Upload)',
      subtitle: 'Publish & boost music or podcasts',
      icon: Icons.cloud_upload_rounded,
      accent: AppTheme.accentPurple,
      pushOnTop: true,
    ),
    CrimeMapsNavDestination(
      route: '/radar',
      label: 'Civic Camera Radar',
      subtitle: 'Public camera transparency',
      icon: Icons.videocam_rounded,
      accent: AppTheme.accentEmerald,
    ),
    CrimeMapsNavDestination(
      route: '/pro',
      label: 'Crime Maps Pro',
      subtitle: 'Ad-free, 3D flyovers & alerts',
      icon: Icons.workspace_premium_rounded,
      accent: AppTheme.accentAmber,
    ),
  ];

  /// Opens the crisp dark Data Sources & Non-Government Disclaimer dialog.
  static Future<void> showDataSourcesDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return const _DataSourcesDisclaimerDialog();
      },
    );
  }

  String? _currentPath(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return null;
    return router.routeInformationProvider.value.uri.path;
  }

  void _navigate(BuildContext context, CrimeMapsNavDestination destination) {
    final router = GoRouter.maybeOf(context);
    Navigator.of(context).pop(); // Close the drawer first.
    if (router == null) return;
    if (destination.pushOnTop) {
      router.push(destination.route);
    } else {
      router.go(destination.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = _currentPath(context);

    return Drawer(
      key: const Key('crime_maps_nav_drawer'),
      backgroundColor: AppTheme.bgDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Dark brand header + sign-in status.
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 6, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF0E1624), Color(0xFF131B29)],
                ),
                border: Border(
                  bottom: BorderSide(color: AppTheme.borderSubtle),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.radar_rounded,
                        color: AppTheme.accentCyan,
                        size: 26,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'HipHop Maps',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Roots, memorials, safety & local sound',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  SizedBox(height: 12),
                  AccountActionChip(),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: <Widget>[
                  for (final destination in destinations)
                    _DrawerItem(
                      destination: destination,
                      selected: currentPath == destination.route,
                      onTap: () => _navigate(context, destination),
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(color: AppTheme.borderSubtle, height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    child: ListTile(
                      key: const Key('nav_drawer_item_customize_map'),
                      visualDensity: const VisualDensity(vertical: -2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppTheme.accentCyan,
                      ),
                      title: const Text(
                        'Customize My Map',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Pick your map layers & interests',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      onTap: () {
                        final navigator = Navigator.of(context);
                        final overlayContext = navigator.context;
                        navigator.pop();
                        unawaited(InterestOnboardingSheet.show(overlayContext));
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    child: ListTile(
                      key: const Key('nav_drawer_item_data_sources'),
                      visualDensity: const VisualDensity(vertical: -2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: const Icon(
                        Icons.policy_outlined,
                        color: AppTheme.textSecondary,
                      ),
                      title: const Text(
                        'Data Sources & Disclaimer',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Official open-data portals & affiliation',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      onTap: () {
                        final navigator = Navigator.of(context);
                        final overlayContext = navigator.context;
                        navigator.pop();
                        unawaited(showDataSourcesDialog(overlayContext));
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Subtle 1-line non-government footer disclaimer.
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppTheme.borderSubtle),
                ),
              ),
              child: const Text(
                'Independent private app — not affiliated with any government entity.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10.5,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataSourcesDisclaimerDialog extends StatelessWidget {
  const _DataSourcesDisclaimerDialog();

  Future<void> _openSourceUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('data_sources_disclaimer_dialog'),
      backgroundColor: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderSubtle),
      ),
      title: const Row(
        children: <Widget>[
          Icon(
            Icons.policy_outlined,
            color: AppTheme.accentCyan,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Data Sources & Disclaimer',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentAmber.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppTheme.accentAmber,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ComplianceConstants.nonGovernmentDisclaimer,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 12.5,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'OFFICIAL PUBLIC OPEN-DATA SOURCES',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 8),
              for (final source in ComplianceConstants.officialDataSources)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => unawaited(_openSourceUrl(source.url)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 6,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.open_in_new_rounded,
                          size: 15,
                          color: AppTheme.accentCyan,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                source.name,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                source.url,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.accentCyan,
                                  fontSize: 11,
                                ),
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
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Close',
            style: TextStyle(
              color: AppTheme.accentCyan,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final CrimeMapsNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Material(
        color: selected
            ? destination.accent.withValues(alpha: 0.14)
            : (destination.isLive
                ? destination.accent.withValues(alpha: 0.08)
                : Colors.transparent),
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
          key: Key('nav_drawer_item_${destination.route.substring(1)}'),
          visualDensity: const VisualDensity(vertical: -2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: destination.isLive
              ? Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Icon(
                      destination.icon,
                      color: destination.accent,
                    ),
                    Positioned(
                      top: -2,
                      right: -3,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppTheme.accentCrimson,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.bgDark,
                            width: 1.4,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppTheme.accentCrimson
                                  .withValues(alpha: 0.85),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Icon(
                  destination.icon,
                  color: selected ? destination.accent : AppTheme.textSecondary,
                ),
          title: Text(
            destination.label,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13.5,
              fontWeight: (selected || destination.isLive)
                  ? FontWeight.w800
                  : FontWeight.w600,
            ),
          ),
          subtitle: Text(
            destination.subtitle,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
          trailing: destination.isLive
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCrimson.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.accentCrimson.withValues(alpha: 0.7),
                    ),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                      color: AppTheme.accentCrimson,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                )
              : (destination.pushOnTop
                  ? const Icon(
                      Icons.open_in_new_rounded,
                      size: 16,
                      color: AppTheme.textSecondary,
                    )
                  : null),
          onTap: onTap,
        ),
      ),
    );
  }
}
