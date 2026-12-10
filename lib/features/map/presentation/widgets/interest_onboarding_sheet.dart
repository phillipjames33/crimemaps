import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/map_interest.dart';
import '../interest_preferences_controller.dart';

/// Sleek dark car-nav Interest Curating sheet shown once on first launch
/// (persisted in Hive CE `user_interests`) and re-openable anytime via
/// "Customize My Map" in the navigation drawer.
class InterestOnboardingSheet extends ConsumerStatefulWidget {
  const InterestOnboardingSheet({super.key});

  static Future<void> show(BuildContext context) {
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
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draftSelection = Set<MapInterest>.of(
      ref.read(interestPreferencesControllerProvider).selectedInterests,
    );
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
    await ref
        .read(interestPreferencesControllerProvider.notifier)
        .saveInterests(_draftSelection);
    if (!mounted) return;
    Navigator.of(context).pop();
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
                          'Choose the layers you want live on your map to eliminate clutter. Re-open anytime from Customize My Map.',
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
                      label: Text(_saving ? 'Saving...' : 'Save My Map'),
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
