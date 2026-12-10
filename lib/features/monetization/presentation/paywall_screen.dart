import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/compliance_constants.dart';
import '../../../core/routing/crime_maps_nav_drawer.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../domain/monetization_repository.dart';
import '../domain/subscription_tier.dart';
import 'monetization_controller.dart';

/// Crime Maps Pro Upgrade and Geofence Push Management Screen.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  SubscriptionPlan _selectedPlan = SubscriptionPlan.proAnnual;
  bool _isPurchasing = false;
  bool _isRestoring = false;

  final ScrollController _scrollController = ScrollController();

  // Controllers for adding custom geofence
  final TextEditingController _geofenceLabelController =
      TextEditingController();
  final TextEditingController _latController =
      TextEditingController(text: '33.7749');
  final TextEditingController _lngController =
      TextEditingController(text: '-84.3964');
  final TextEditingController _radiusController =
      TextEditingController(text: '1200');
  final TextEditingController _geohashController =
      TextEditingController(text: 'dnh1');

  @override
  void dispose() {
    _scrollController.dispose();
    _geofenceLabelController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _radiusController.dispose();
    _geohashController.dispose();
    super.dispose();
  }

  void _focusUpgradeSection() {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router != null) {
      final String loc = router.routerDelegate.currentConfiguration.uri.path;
      if (loc != '/pro') {
        router.go('/pro');
        return;
      }
    }
    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  void _showGeofenceLimitUpgradeDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: const Key('geofence_limit_dialog'),
          backgroundColor: AppTheme.surfaceDark,
          title: const Row(
            children: <Widget>[
              Icon(Icons.lock_outline, color: AppTheme.accentAmber),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '2-Zone Free Limit Reached',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'Free accounts include up to ${MonetizationRepository.freeGeofenceLimit} '
            'custom geofence alert zones. Upgrade to Crime Maps Pro for '
            'unlimited custom alert zones — or remove an existing zone first.',
            style: TextStyle(color: AppTheme.textSecondary, height: 1.4),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Not Now'),
            ),
            ElevatedButton(
              key: const Key('geofence_limit_upgrade_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: const Color(0xFF06131F),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _focusUpgradeSection();
              },
              child: const Text('Upgrade to Pro'),
            ),
          ],
        );
      },
    );
  }

  void _handleAddGeofencePressed(EntitlementState state) {
    if (!state.isPro &&
        state.savedGeofences.length >=
            MonetizationRepository.freeGeofenceLimit) {
      _showGeofenceLimitUpgradeDialog();
      return;
    }
    _showAddGeofenceDialog();
  }

  void _showAddGeofenceDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          title: const Row(
            children: <Widget>[
              Icon(Icons.add_location_alt, color: AppTheme.accentCyan),
              SizedBox(width: 8),
              Text('Add Alert Geofence', style: TextStyle(fontSize: 16)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  key: const Key('geofence_label_field'),
                  controller: _geofenceLabelController,
                  decoration: const InputDecoration(
                    labelText: 'Label (e.g., Home, Kids School)',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        key: const Key('geofence_lat_field'),
                        controller: _latController,
                        decoration:
                            const InputDecoration(labelText: 'Latitude'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const Key('geofence_lng_field'),
                        controller: _lngController,
                        decoration:
                            const InputDecoration(labelText: 'Longitude'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        key: const Key('geofence_radius_field'),
                        controller: _radiusController,
                        decoration:
                            const InputDecoration(labelText: 'Radius (m)'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const Key('geofence_geohash_field'),
                        controller: _geohashController,
                        decoration:
                            const InputDecoration(labelText: 'Geohash'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: const Key('geofence_save_button'),
              onPressed: () async {
                final String label = _geofenceLabelController.text.trim();
                if (label.isEmpty) return;

                final double lat =
                    double.tryParse(_latController.text.trim()) ?? 33.7749;
                final double lng =
                    double.tryParse(_lngController.text.trim()) ?? -84.3964;
                final double radius =
                    double.tryParse(_radiusController.text.trim()) ?? 1200;
                final String geohash = _geohashController.text.trim().isEmpty
                    ? 'dnh1'
                    : _geohashController.text.trim();

                final SavedGeofence fence = SavedGeofence(
                  id: 'geo-${DateTime.now().millisecondsSinceEpoch}',
                  label: label,
                  latitude: lat,
                  longitude: lng,
                  radiusMeters: radius,
                  geohashPrefix: geohash,
                  alertsEnabled: true,
                );

                Navigator.of(dialogContext).pop();
                try {
                  await ref
                      .read(monetizationControllerProvider.notifier)
                      .addGeofence(fence);
                  _geofenceLabelController.clear();
                } on FreeGeofenceLimitExceededException {
                  if (mounted) {
                    _showGeofenceLimitUpgradeDialog();
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppTheme.accentCrimson,
                        content: Text('Could not save geofence: $e'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Save & Subscribe'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleUpgrade() async {
    if (_isPurchasing) return;
    setState(() => _isPurchasing = true);
    final ProPricingOffer pricing =
        ref.read(proPricingOfferProvider).valueOrNull ??
            const ProPricingOffer();
    final SubscriptionPlan targetPlan = _effectiveSelectedPlan(pricing);
    try {
      final EntitlementState updated = await ref
          .read(monetizationControllerProvider.notifier)
          .upgradeToPro(targetPlan);
      if (!mounted) return;
      if (updated.isPro) {
        final String successMessage;
        switch (updated.activePlan) {
          case SubscriptionPlan.proAnnual:
            successMessage = 'Upgraded to Crime Maps Pro Annual!';
          case SubscriptionPlan.proWeekly:
            successMessage = 'Upgraded to Crime Maps Pro Weekly!';
          case SubscriptionPlan.proMonthly:
          case SubscriptionPlan.free:
            successMessage = 'Upgraded to Crime Maps Pro Monthly!';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentEmerald,
            content: Text(successMessage),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentCrimson,
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPurchasing = false);
      }
    }
  }

  Future<void> _handleRestore() async {
    if (_isRestoring) return;
    setState(() => _isRestoring = true);
    try {
      final EntitlementState restored = await ref
          .read(monetizationControllerProvider.notifier)
          .restorePurchases();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor:
              restored.isPro ? AppTheme.accentEmerald : AppTheme.surfaceElevated,
          content: Text(
            restored.isPro
                ? 'Purchases restored — Crime Maps Pro is active!'
                : 'No active Pro subscriptions found to restore.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentCrimson,
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EntitlementState> stateAsync =
        ref.watch(monetizationControllerProvider);
    final ProPricingOffer pricing =
        ref.watch(proPricingOfferProvider).valueOrNull ??
            const ProPricingOffer();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      drawer: const CrimeMapsNavDrawer(),
      appBar: AppBar(
        title: const Text('Crime Maps Pro'),
        actions: <Widget>[
          TextButton(
            key: const Key('paywall_restore_button'),
            onPressed: _isRestoring ? null : _handleRestore,
            child: const Text(
              'Restore',
              style: TextStyle(color: AppTheme.accentCyan),
            ),
          ),
          const AccountActionChip(),
        ],
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object err, StackTrace st) => Center(
          child: Text('Error loading subscription: $err',
              style: const TextStyle(color: AppTheme.accentCrimson)),
        ),
        data: (EntitlementState state) {
          final bool isPro = state.isPro;

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildHeroBanner(isPro, state),
                    const SizedBox(height: 20),
                    _buildComparisonCard(),
                    const SizedBox(height: 20),
                    if (!isPro) ...<Widget>[
                      _buildPricingPlans(pricing),
                      const SizedBox(height: 20),
                      _buildUpgradeButton(pricing),
                      const SizedBox(height: 24),
                    ],
                    _buildCustomGeofenceSection(state),
                    const SizedBox(height: 24),
                    _buildSubscriptionLegalFooter(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner(bool isPro, EntitlementState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPro
              ? <Color>[
                  AppTheme.accentEmerald.withValues(alpha: 0.2),
                  AppTheme.surfaceElevated,
                ]
              : <Color>[
                  AppTheme.accentCyan.withValues(alpha: 0.15),
                  AppTheme.surfaceElevated,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPro ? AppTheme.accentEmerald : AppTheme.accentCyan,
          width: 1.5,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isPro
                  ? AppTheme.accentEmerald.withValues(alpha: 0.2)
                  : AppTheme.accentCyan.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPro ? Icons.verified : Icons.security,
              color: isPro ? AppTheme.accentEmerald : AppTheme.accentCyan,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      isPro ? 'Crime Maps Pro Active' : 'Upgrade to Pro',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isPro
                            ? AppTheme.accentEmerald
                            : AppTheme.accentAmber,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isPro ? 'PRO' : 'FREE TIER',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isPro
                      ? 'Unlimited custom geofence alerts, in-app live traffic turn-by-turn, Street View, 3D flyover, and 100% ad-free experience unlocked.'
                      : 'Unlock unlimited alert zones, in-app live traffic & Street View, Photorealistic 3D Tiles flyover, and a 100% ad-free experience.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard() {
    return Card(
      color: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Feature Comparison',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const Divider(height: 20, color: AppTheme.borderSubtle),
            _buildComparisonRow(
              feature: 'Custom Geofence Alert Zones',
              freeTier: '2 Free Zones',
              proTier: 'Unlimited Custom Zones',
            ),
            _buildComparisonRow(
              feature: 'Live Traffic Turn-by-Turn & Street View',
              freeTier: 'External Maps Link',
              proTier: 'In-App Turn-by-Turn & Street View',
            ),
            _buildComparisonRow(
              feature: '3D Street Flyover',
              freeTier: '2D Map Preview',
              proTier: 'Photorealistic 3D Tiles',
            ),
            _buildComparisonRow(
              feature: 'Ad-Free Experience',
              freeTier: 'Free + Sponsor Banner',
              proTier: '100% Ad-Free Experience',
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonRow({
    required String feature,
    required String freeTier,
    required String proTier,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Text(
              feature,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              freeTier,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: <Widget>[
                const Icon(Icons.check_circle,
                    size: 14, color: AppTheme.accentCyan),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    proTier,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  SubscriptionPlan _effectiveSelectedPlan(ProPricingOffer pricing) {
    if (_selectedPlan == SubscriptionPlan.proWeekly && !pricing.hasWeeklyPlan) {
      return SubscriptionPlan.proAnnual;
    }
    return _selectedPlan;
  }

  Widget _buildPricingPlans(ProPricingOffer pricing) {
    final String? introOfferLabel = pricing.annualIntroOfferLabel?.trim();
    final bool hasIntroOffer =
        introOfferLabel != null && introOfferLabel.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Select Membership',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _buildPlanSelector(
                key: const Key('plan_annual_card'),
                plan: SubscriptionPlan.proAnnual,
                effectiveSelected: _effectiveSelectedPlan(pricing),
                title: 'Pro Annual',
                price: '${pricing.annualPriceString} / yr',
                badge: 'SAVE 40%',
                secondaryBadge: hasIntroOffer ? introOfferLabel : null,
                secondaryBadgeKey: const Key('annual_intro_offer_badge'),
                subtitle:
                    'Equivalent to ${pricing.annualMonthlyEquivalentString}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPlanSelector(
                key: const Key('plan_monthly_card'),
                plan: SubscriptionPlan.proMonthly,
                effectiveSelected: _effectiveSelectedPlan(pricing),
                title: 'Pro Monthly',
                price: '${pricing.monthlyPriceString} / mo',
                badge: null,
                subtitle: 'Flexible month-to-month',
              ),
            ),
          ],
        ),
        if (pricing.hasWeeklyPlan) ...<Widget>[
          const SizedBox(height: 10),
          _buildPlanSelector(
            key: const Key('plan_weekly_card'),
            plan: SubscriptionPlan.proWeekly,
            effectiveSelected: _effectiveSelectedPlan(pricing),
            title: 'Pro Weekly',
            price: '${pricing.weeklyPriceString} / wk',
            badge: 'FLEXIBLE',
            subtitle: 'Short-term weekly access • Cancel anytime',
          ),
        ],
      ],
    );
  }

  Widget _buildPlanSelector({
    required Key key,
    required SubscriptionPlan plan,
    required SubscriptionPlan effectiveSelected,
    required String title,
    required String price,
    required String? badge,
    String? secondaryBadge,
    Key? secondaryBadgeKey,
    required String subtitle,
  }) {
    final bool isSelected = effectiveSelected == plan;

    return InkWell(
      key: key,
      onTap: () => setState(() => _selectedPlan = plan),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentCyan.withValues(alpha: 0.12)
              : AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.accentCyan : AppTheme.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (badge != null || secondaryBadge != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: <Widget>[
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    if (secondaryBadge != null)
                      Container(
                        key: secondaryBadgeKey,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentEmerald,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          secondaryBadge,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isSelected ? AppTheme.accentCyan : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeButton(ProPricingOffer pricing) {
    final SubscriptionPlan effectivePlan = _effectiveSelectedPlan(pricing);
    final String? introOfferLabel = pricing.annualIntroOfferLabel?.trim();
    final String ctaLabel;
    switch (effectivePlan) {
      case SubscriptionPlan.proAnnual:
        if (introOfferLabel != null && introOfferLabel.isNotEmpty) {
          ctaLabel =
              'Start $introOfferLabel • ${pricing.annualPriceString} / Year';
        } else {
          ctaLabel = 'Upgrade Now • ${pricing.annualPriceString} / Year';
        }
      case SubscriptionPlan.proWeekly:
        ctaLabel = 'Upgrade Now • ${pricing.weeklyPriceString} / Week';
      case SubscriptionPlan.proMonthly:
      case SubscriptionPlan.free:
        ctaLabel = 'Upgrade Now • ${pricing.monthlyPriceString} / Month';
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        key: const Key('paywall_upgrade_button'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentCyan,
          foregroundColor: const Color(0xFF06131F),
        ),
        onPressed: _isPurchasing ? null : _handleUpgrade,
        child: _isPurchasing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF06131F),
                ),
              )
            : Text(
                ctaLabel,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildCustomGeofenceSection(EntitlementState state) {
    final bool atFreeLimit = !state.isPro &&
        state.savedGeofences.length >= MonetizationRepository.freeGeofenceLimit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const Expanded(
              child: Row(
                children: <Widget>[
                  Icon(Icons.radar, color: AppTheme.accentAmber, size: 20),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Custom Geofences & FCM Alert Zones',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              key: const Key('geofence_quota_badge'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: state.isPro
                    ? AppTheme.accentEmerald.withValues(alpha: 0.16)
                    : atFreeLimit
                        ? AppTheme.accentAmber.withValues(alpha: 0.16)
                        : AppTheme.accentCyan.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: state.isPro
                      ? AppTheme.accentEmerald
                      : atFreeLimit
                          ? AppTheme.accentAmber
                          : AppTheme.accentCyan,
                ),
              ),
              child: Text(
                state.isPro
                    ? '${state.savedGeofences.length} • Unlimited'
                    : '${state.savedGeofences.length}/${MonetizationRepository.freeGeofenceLimit} Free',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: state.isPro
                      ? AppTheme.accentEmerald
                      : atFreeLimit
                          ? AppTheme.accentAmber
                          : AppTheme.accentCyan,
                ),
              ),
            ),
            IconButton(
              key: const Key('add_geofence_button'),
              icon: Icon(
                atFreeLimit ? Icons.lock_outline : Icons.add_circle,
                color: atFreeLimit ? AppTheme.accentAmber : AppTheme.accentCyan,
              ),
              onPressed: () => _handleAddGeofencePressed(state),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          state.isPro
              ? 'Manage unlimited personal safety perimeters and subscribed push alert channels.'
              : 'Free accounts include up to ${MonetizationRepository.freeGeofenceLimit} custom safety perimeters. Upgrade to Pro for unlimited zones.',
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 12),

        // Subscribed Topics Chips
        const Text(
          'Active FCM Alert Subscriptions:',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: state.subscribedFcmTopics.map((String topic) {
            return Chip(
              key: Key('fcm_chip_$topic'),
              backgroundColor: AppTheme.surfaceElevated,
              side: const BorderSide(color: AppTheme.borderSubtle),
              label: Text(
                topic,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.accentCyan,
                  fontWeight: FontWeight.w600,
                ),
              ),
              deleteIcon: const Icon(Icons.close, size: 14),
              onDeleted: () {
                ref
                    .read(monetizationControllerProvider.notifier)
                    .toggleFcmTopic(topic, false);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Geofences List
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.savedGeofences.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            final SavedGeofence fence = state.savedGeofences[index];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.location_pin,
                      color: AppTheme.accentAmber, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          fence.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${fence.latitude.toStringAsFixed(4)}, ${fence.longitude.toStringAsFixed(4)} • Radius: ${fence.radiusMeters.toInt()}m • Topic: geo_${fence.geohashPrefix}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('delete_geofence_${fence.id}'),
                    icon: const Icon(Icons.delete_outline,
                        color: AppTheme.accentCrimson, size: 18),
                    onPressed: () {
                      ref
                          .read(monetizationControllerProvider.notifier)
                          .removeGeofence(fence.id);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _openExternalLink(String url) async {
    final Uri uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildSubscriptionLegalFooter() {
    return Container(
      key: const Key('paywall_legal_footer'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Subscriptions renew automatically unless canceled at least 24 hours '
            'before the end of the current period in your App Store or Google Play '
            'account settings. Record removal is always 100% free and never '
            'requires a Pro membership.',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: <Widget>[
              TextButton(
                key: const Key('paywall_privacy_link'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () =>
                    _openExternalLink(ComplianceConstants.privacyPolicyUrl),
                child: const Text(
                  'Privacy Policy',
                  style: TextStyle(fontSize: 12, color: AppTheme.accentCyan),
                ),
              ),
              TextButton(
                key: const Key('paywall_terms_link'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () =>
                    _openExternalLink(ComplianceConstants.termsOfServiceUrl),
                child: const Text(
                  'Terms of Service',
                  style: TextStyle(fontSize: 12, color: AppTheme.accentCyan),
                ),
              ),
              TextButton(
                key: const Key('paywall_removal_link'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () =>
                    _openExternalLink(ComplianceConstants.freeRemovalPortalUrl),
                child: const Text(
                  'Free Record Removal',
                  style: TextStyle(fontSize: 12, color: AppTheme.accentEmerald),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
