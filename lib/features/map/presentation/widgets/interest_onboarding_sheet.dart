import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../monetization/presentation/monetization_controller.dart';
import '../../../monetization/presentation/paywall_screen.dart';
import '../../domain/map_interest.dart';
import '../interest_preferences_controller.dart';

/// Sleek dark car-nav Interest Curating sheet shown once on first launch
/// (persisted in Hive CE `user_interests`) and re-openable anytime via
/// "Customize My Map" in the navigation drawer.
///
/// On initial first-launch onboarding only (when `!isPro`), launching the
/// curated map surfaces a non-blocking Day-0 Pro intro card with clear
/// "Explore Pro Plans" and "Continue Free" actions.
class InterestOnboardingSheet extends ConsumerStatefulWidget {
  const InterestOnboardingSheet({super.key});

  static OverlayEntry? _activeDay0ProOverlay;

  /// Dismisses any active non-blocking Day-0 Pro intro overlay card.
  static void dismissDay0ProIntro() {
    final OverlayEntry? entry = _activeDay0ProOverlay;
    _activeDay0ProOverlay = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  static Future<void> show(BuildContext context) {
    dismissDay0ProIntro();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return const InterestOnboardingSheet();
      },
    );
  }

  @override
  ConsumerState<InterestOnboardingSheet> createState() =>
      _InterestOnboardingSheetState();
}

class _InterestOnboardingSheetState
    extends ConsumerState<InterestOnboardingSheet> {
  late Set<MapInterest> _draftSelection;
  late bool _isInitialOnboarding;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final InterestPreferencesState prefs =
        ref.read(interestPreferencesControllerProvider);
    _draftSelection = Set<MapInterest>.of(prefs.selectedInterests);
    _isInitialOnboarding = !prefs.hasCompletedOnboarding;
  }

  void _toggle(MapInterest interest) {
    setState(() {
      if (!_draftSelection.add(interest)) {
        _draftSelection.remove(interest);
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_draftSelection.length == MapInterest.values.length) {
        _draftSelection = <MapInterest>{MapInterest.mugshotsArrests};
      } else {
        _draftSelection = MapInterest.values.toSet();
      }
    });
  }

  Future<void> _saveAndClose() async {
    if (_saving) return;
    setState(() => _saving = true);
    final bool shouldShowDay0ProIntro = _isInitialOnboarding &&
        !(ref.read(monetizationControllerProvider).valueOrNull?.isPro ?? false);
    final OverlayState? overlay = Overlay.maybeOf(context);
    final NavigatorState navigator = Navigator.of(context);
    final GoRouter? router = GoRouter.maybeOf(context);

    await ref
        .read(interestPreferencesControllerProvider.notifier)
        .saveInterests(_draftSelection);
    if (!mounted) return;
    navigator.pop();

    if (shouldShowDay0ProIntro && overlay != null && overlay.mounted) {
      _showDay0ProIntroCard(
        overlay: overlay,
        navigator: navigator,
        router: router,
      );
    }
  }

  static void _showDay0ProIntroCard({
    required OverlayState overlay,
    required NavigatorState navigator,
    required GoRouter? router,
  }) {
    InterestOnboardingSheet.dismissDay0ProIntro();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        final Size screenSize = MediaQuery.sizeOf(overlayContext);
        final EdgeInsets padding = MediaQuery.paddingOf(overlayContext);
        final bool isWideViewport = screenSize.width >= 600;

        final Widget card = _Day0ProIntroCard(
          onExplorePro: () {
            InterestOnboardingSheet.dismissDay0ProIntro();
            if (router != null) {
              router.go('/pro');
            } else if (navigator.mounted) {
              unawaited(
                navigator.push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext routeContext) =>
                        const PaywallScreen(),
                  ),
                ),
              );
            }
          },
          onContinueFree: InterestOnboardingSheet.dismissDay0ProIntro,
        );

        if (isWideViewport) {
          return Positioned(
            right: 16,
            bottom: padding.bottom + 16,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: card,
            ),
          );
        }

        return Positioned(
          left: 14,
          right: 14,
          bottom: padding.bottom + 14,
          child: card,
        );
      },
    );
    InterestOnboardingSheet._activeDay0ProOverlay = entry;
    overlay.insert(entry);
  }

  IconData _iconFor(MapInterest interest) {
    switch (interest) {
      case MapInterest.mugshotsArrests:
        return Icons.badge_outlined;
      case MapInterest.cameraRadar:
        return Icons.videocam_rounded;
      case MapInterest.hipHopMemorials:
        return Icons.auto_stories_rounded;
      case MapInterest.creatorPins:
        return Icons.podcasts_rounded;
      case MapInterest.livePinsCommunity:
        return Icons.forum_rounded;
      case MapInterest.historicalNeighborhoods:
        return Icons.layers_outlined;
    }
  }

  Color _accentFor(MapInterest interest) {
    switch (interest) {
      case MapInterest.mugshotsArrests:
        return AppTheme.accentCrimson;
      case MapInterest.cameraRadar:
        return AppTheme.accentCyan;
      case MapInterest.hipHopMemorials:
        return AppTheme.accentAmber;
      case MapInterest.creatorPins:
        return const Color(0xFFEC4899);
      case MapInterest.livePinsCommunity:
        return const Color(0xFFF97316);
      case MapInterest.historicalNeighborhoods:
        return AppTheme.accentPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allSelected = _draftSelection.length == MapInterest.values.length;

    return SafeArea(
      key: const Key('interest_onboarding_sheet'),
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Drag handle
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.accentCyan.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppTheme.accentCyan,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Curate Your Map — Pick Your Interests',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.1,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Personalize HipHop Maps — curate Top 20 Rappers, Culture Spots, HipHop Family Tree & civic layers to eliminate clutter. Re-open anytime from Customize My Map.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '${_draftSelection.length} of ${MapInterest.values.length} layers active',
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    key: const Key('interest_onboarding_select_all'),
                    onPressed: _toggleSelectAll,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      allSelected ? 'Minimal View' : 'Select All',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: MapInterest.values.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final interest = MapInterest.values[index];
                    final selected = _draftSelection.contains(interest);
                    final accent = _accentFor(interest);

                    return InkWell(
                      key: Key('interest_card_${interest.name}'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _toggle(interest),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? accent.withValues(alpha: 0.14)
                              : AppTheme.surfaceElevated.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? accent : AppTheme.borderSubtle,
                            width: selected ? 1.5 : 1.0,
                          ),
                          boxShadow: selected
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.22),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: selected
                                    ? accent.withValues(alpha: 0.22)
                                    : AppTheme.bgDark,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _iconFor(interest),
                                color: selected
                                    ? accent
                                    : AppTheme.textSecondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    interest.title,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    interest.subtitle,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: selected ? accent : AppTheme.textSecondary,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const Key('interest_onboarding_save_button'),
                      onPressed: _saving ? null : () => unawaited(_saveAndClose()),
                      icon: const Icon(Icons.check_rounded, size: 19),
                      label: Text(
                        _saving
                            ? 'Saving...'
                            : _isInitialOnboarding
                                ? 'Launch My Curated Map'
                                : 'Save My Map',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Day0ProIntroCard extends StatelessWidget {
  const _Day0ProIntroCard({
    required this.onExplorePro,
    required this.onContinueFree,
  });

  final VoidCallback onExplorePro;
  final VoidCallback onContinueFree;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('day0_pro_intro_card'),
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppTheme.accentCyan.withValues(alpha: 0.65),
            width: 1.4,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: AppTheme.accentCyan.withValues(alpha: 0.55),
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.accentCyan,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Upgrade to Crime Maps Pro',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Your curated HipHop Maps experience is live. Go Pro anytime for full access:',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('day0_pro_close_button'),
                  onPressed: onContinueFree,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _Day0ProPerkRow(
              icon: Icons.block_rounded,
              text: '100% Ad-Free across HipHop Maps, Culture Spots & memorials',
            ),
            const SizedBox(height: 6),
            const _Day0ProPerkRow(
              icon: Icons.navigation_rounded,
              text: 'In-App 3D Car-Nav & Photorealistic 3D Flyover',
            ),
            const SizedBox(height: 6),
            const _Day0ProPerkRow(
              icon: Icons.radar_rounded,
              text: 'Unlimited Custom Alert Zones & FCM push alerts',
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    key: const Key('day0_pro_continue_free_button'),
                    onPressed: onContinueFree,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text(
                      'Continue Free',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    key: const Key('day0_pro_explore_button'),
                    onPressed: onExplorePro,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentCyan,
                      foregroundColor: const Color(0xFF06131F),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text(
                      'Explore Pro Plans',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Day0ProPerkRow extends StatelessWidget {
  const _Day0ProPerkRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 15, color: AppTheme.accentCyan),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
