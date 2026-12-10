import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'ad_service.dart';

/// Sleek dark choice sheet shown to Free-tier users who tap **3D Flyover** when
/// a rewarded video ad unit (or mock preview) is available.
///
/// Offers two transparent choices:
/// 1. **Unlock Crime Maps Pro (Unlimited 3D & Ad-Free)**
/// 2. **Watch 1 Short Ad for a Free 3D Peek** (unlocks 3D Flyover for the
///    current session upon reward).
///
/// Never shown on Record Removal / Expungement flows (which remain 100% free
/// and ad-free).
class Rewarded3dChoiceSheet extends StatefulWidget {
  const Rewarded3dChoiceSheet({
    super.key,
    required this.targetId,
    required this.locationLabel,
    required this.onUpgradeToPro,
    required this.onUnlocked3d,
  });

  final String targetId;
  final String locationLabel;
  final VoidCallback onUpgradeToPro;
  final VoidCallback onUnlocked3d;

  static Future<void> show(
    BuildContext context, {
    required String targetId,
    required String locationLabel,
    required VoidCallback onUpgradeToPro,
    required VoidCallback onUnlocked3d,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: AppTheme.borderSubtle),
            ),
          ),
          child: Rewarded3dChoiceSheet(
            targetId: targetId,
            locationLabel: locationLabel,
            onUpgradeToPro: onUpgradeToPro,
            onUnlocked3d: onUnlocked3d,
          ),
        );
      },
    );
  }

  @override
  State<Rewarded3dChoiceSheet> createState() => _Rewarded3dChoiceSheetState();
}

class _Rewarded3dChoiceSheetState extends State<Rewarded3dChoiceSheet> {
  bool _loadingAd = false;

  void _handleUpgrade() {
    Navigator.of(context).pop();
    widget.onUpgradeToPro();
  }

  Future<void> _handleWatchRewardedAd() async {
    if (_loadingAd) return;
    setState(() => _loadingAd = true);

    await AdService.showRewarded3dUnlock(
      onRewardEarned: () {
        AdService.markSession3dUnlocked(widget.targetId);
        if (!mounted) return;
        Navigator.of(context).pop();
        widget.onUnlocked3d();
      },
      onUnavailable: () {
        if (!mounted) return;
        setState(() => _loadingAd = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            duration: Duration(seconds: 3),
            content: Text(
              'Short sponsor video is unavailable right now. Unlock Crime Maps Pro for unlimited 3D Flyover.',
            ),
          ),
        );
      },
    );

    if (mounted && _loadingAd) {
      setState(() => _loadingAd = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: Column(
          key: const Key('rewarded_3d_choice_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.accentAmber.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: AppTheme.accentAmber.withValues(alpha: 0.55),
                    ),
                  ),
                  child: const Icon(
                    Icons.view_in_ar_rounded,
                    color: AppTheme.accentAmber,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        '3D PHOTOREALISTIC FLYOVER',
                        style: TextStyle(
                          color: AppTheme.accentAmber,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.locationLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Inspect the surrounding street in interactive 3D with Pro or unlock a free session peek.',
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
            const SizedBox(height: 18),
            ElevatedButton.icon(
              key: const Key('rewarded_3d_upgrade_pro_button'),
              onPressed: _loadingAd ? null : _handleUpgrade,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: const Color(0xFF06131F),
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_rounded, size: 20),
              label: const Text(
                'Unlock Crime Maps Pro (Unlimited 3D & Ad-Free)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('rewarded_3d_watch_ad_button'),
              onPressed: _loadingAd
                  ? null
                  : () => unawaited(_handleWatchRewardedAd()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                side: BorderSide(
                  color: AppTheme.accentAmber.withValues(alpha: 0.7),
                  width: 1.2,
                ),
                backgroundColor: AppTheme.accentAmber.withValues(alpha: 0.1),
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: _loadingAd
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.accentAmber,
                      ),
                    )
                  : const Icon(
                      Icons.play_circle_outline_rounded,
                      size: 20,
                      color: AppTheme.accentAmber,
                    ),
              label: Text(
                _loadingAd
                    ? 'Loading short sponsor video...'
                    : 'Watch 1 Short Ad for a Free 3D Peek',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
