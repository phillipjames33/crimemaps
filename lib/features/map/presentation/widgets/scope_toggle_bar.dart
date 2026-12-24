import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../culture_spots/domain/culture_spot_model.dart';
import '../../../incidents/domain/incident_model.dart';
import '../../../incidents/domain/incident_repository.dart';
import '../../../incidents/presentation/incident_providers.dart';
import '../../domain/decluttered_pin_feed.dart';
import '../map_controller.dart';

/// Minimalist frosted-glass top floating search bar for the full-screen dark
/// car-nav map.
///
/// Collapsed by default on launch (`~52px` tall) so the map canvas stays
/// unobstructed:
/// - Left: `☰` 3-bar menu trigger (`Key('map_nav_menu_button')`)
/// - Center: Incident / memorial / city search input + clear `×` button
/// - Right: Filter Control Panel toggle (`Key('map_filter_toggle_button')`)
///   with a subtle cyan dot indicator whenever any filter is active.
///
/// Expanding the Filter Control Panel reveals scope pills (`City`,
/// `My Area (5 mi)`, `State`), all 10 Top Hip-Hop city quick-jump presets
/// (with inline city filter), active-tab filters, and map layers & view controls.
class ScopeToggleBar extends ConsumerStatefulWidget {
  const ScopeToggleBar({
    super.key,
    this.onOpenMenu,
    this.onNavigateToQuery,
    this.liveMugshotCount,
  });

  /// Triggered when tapping the upper-left `☰` button. Defaults to opening the
  /// nearest enclosing [Scaffold]'s drawer.
  final VoidCallback? onOpenMenu;

  /// Triggered when tapping the compact Navigate icon in the search pill for a
  /// typed address, place, ZIP, or city query.
  final void Function(String query)? onNavigateToQuery;

  /// Optional live mugshot count override for the Crime tab `Live • 15m Sync`
  /// status pill. When omitted, automatically derived from
  /// [scopedIncidentsProvider].
  final int? liveMugshotCount;

  @override
  ConsumerState<ScopeToggleBar> createState() => _ScopeToggleBarState();
}

class _ScopeToggleBarState extends ConsumerState<ScopeToggleBar> {
  late final TextEditingController _searchController;
  late final TextEditingController _cityFilterController;
  String _cityFilter = '';
  bool _panelExpanded = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _cityFilterController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cityFilterController.dispose();
    super.dispose();
  }

  void _handleOpenMenu(BuildContext context) {
    if (widget.onOpenMenu != null) {
      widget.onOpenMenu!();
      return;
    }
    Scaffold.maybeOf(context)?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final viewport = ref.watch(mapControllerProvider);
    final controller = ref.read(mapControllerProvider.notifier);

    final bool isHipHopMode =
        viewport.activeCategoryMode == MapCategoryMode.hipHop;
    final bool hasActiveFilter = isHipHopMode
        ? (viewport.activeCultureSpotFilter != null ||
            viewport.showTopDjsFocus ||
            viewport.showTopProducersFocus)
        : (viewport.selectedCategory != null ||
            viewport.highSeverityOnly ||
            viewport.showMugshotsOnly ||
            viewport.showSavedOnly);

    final int crimeMugshotCount = !isHipHopMode
        ? (widget.liveMugshotCount ??
            ref.watch(scopedIncidentsProvider).maybeWhen(
              data: (List<Incident> list) => list.where((Incident i) {
                final offender = i.allegedOffender;
                return offender != null &&
                    !offender.redacted &&
                    (offender.bookingPhotoUrl ?? '').trim().isNotEmpty;
              }).length,
              orElse: () => 0,
            ))
        : 0;

    final bool isTilted3d = viewport.tilt > 0.0;
    final trimmedCityFilter = _cityFilter.trim().toLowerCase();
    final filteredCities = trimmedCityFilter.isEmpty
        ? MapController.cityPresets
        : MapController.cityPresets.where((CityPreset p) {
            return p.cityName.toLowerCase().contains(trimmedCityFilter) ||
                p.stateCode.toLowerCase().contains(trimmedCityFilter) ||
                p.zipCode.contains(trimmedCityFilter);
          }).toList(growable: false);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Sleek ~52px frosted-glass search pill (collapsed state).
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  key: const Key('map_search_pill'),
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xD90E1624),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: _panelExpanded
                          ? AppTheme.accentCyan.withValues(alpha: 0.55)
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: <Widget>[
                      // Upper-left 3-bar menu button
                      IconButton(
                        key: const Key('map_nav_menu_button'),
                        tooltip: 'Open navigation menu',
                        icon: const Icon(
                          Icons.menu_rounded,
                          size: 22,
                          color: AppTheme.textPrimary,
                        ),
                        onPressed: () => _handleOpenMenu(context),
                      ),
                      // Center search field
                      Expanded(
                        child: TextField(
                          key: const Key('map_search_field'),
                          controller: _searchController,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13.5,
                          ),
                          textInputAction: TextInputAction.search,
                          onChanged: controller.setSearchQuery,
                          onSubmitted: controller.submitSearch,
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 12,
                            ),
                            hintText: isHipHopMode
                                ? 'Search rappers, DJs, producers, studios, or city...'
                                : 'Search incidents, mugshots, or city...',
                            hintStyle: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      if (viewport.searchQuery.trim().isNotEmpty &&
                          widget.onNavigateToQuery != null)
                        IconButton(
                          key: const Key('map_search_navigate_button'),
                          tooltip: 'Navigate to searched place',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.directions_rounded,
                            size: 19,
                            color: AppTheme.accentCyan,
                          ),
                          onPressed: () {
                            final query = viewport.searchQuery.trim();
                            if (query.isEmpty) return;
                            FocusScope.of(context).unfocus();
                            setState(() {
                              _panelExpanded = false;
                            });
                            widget.onNavigateToQuery!(query);
                          },
                        ),
                      if (viewport.searchQuery.isNotEmpty)
                        IconButton(
                          key: const Key('map_search_clear_button'),
                          tooltip: 'Clear search',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppTheme.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                        ),
                      // Right Filter Control Panel toggle with active badge dot
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          IconButton(
                            key: const Key('map_filter_toggle_button'),
                            tooltip: 'Map filters & layer controls',
                            icon: Icon(
                              _panelExpanded
                                  ? Icons.tune_rounded
                                  : (hasActiveFilter
                                      ? Icons.filter_alt_rounded
                                      : Icons.tune_rounded),
                              size: 21,
                              color: (_panelExpanded || hasActiveFilter)
                                  ? AppTheme.accentCyan
                                  : AppTheme.textPrimary,
                            ),
                            onPressed: () {
                              setState(() {
                                _panelExpanded = !_panelExpanded;
                              });
                            },
                          ),
                          if (hasActiveFilter)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: IgnorePointer(
                                child: Container(
                                  key: const Key('map_filter_active_badge'),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentCyan,
                                    shape: BoxShape.circle,
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: AppTheme.accentCyan
                                            .withValues(alpha: 0.7),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bold mutually exclusive HipHop | Crime segmented two-tab bar.
            const SizedBox(height: 8),
            _MapCategoryTwoTabBar(
              activeMode: viewport.activeCategoryMode,
              onSelectMode: controller.setCategoryMode,
            ),

            // HipHop horizontal filter strip: All, Top 20 DJs, Top 20 Producers,
            // and Culture Spots (visible ONLY on HipHop tab — zero Crime bleed).
            if (isHipHopMode) ...<Widget>[
              const SizedBox(height: 6),
              _CultureSpotFilterStrip(
                activeFilter: viewport.activeCultureSpotFilter,
                showTopDjsFocus: viewport.showTopDjsFocus,
                showTopProducersFocus: viewport.showTopProducersFocus,
                onSelectFilter: controller.setCultureSpotFilter,
                onToggleTopDjs: controller.toggleTopDjsFocus,
                onToggleTopProducers: controller.toggleTopProducersFocus,
              ),
            ] else ...<Widget>[
              // Crime 1-tap quick-filter strip: All Arrests & Crime | Mugshots
              // Only | Live • 15m Sync (STRICTLY hidden on HipHop tab).
              const SizedBox(height: 6),
              _CrimeQuickFilterStrip(
                showMugshotsOnly: viewport.showMugshotsOnly,
                liveMugshotCount: crimeMugshotCount,
                onSelectAll: () => controller.setOnlyWithMugshots(false),
                onToggleMugshotsOnly: controller.toggleMugshotsOnly,
              ),
            ],

            // Expandable frosted Filter Control Panel directly below the pill.
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 220),
              sizeCurve: Curves.easeOutCubic,
              crossFadeState: _panelExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      key: const Key('map_filter_control_panel'),
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.62,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xE60E1624),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // 1. Scope: City (Primary) | My Area (5 mi) | State
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const _SectionLabel('SCOPE'),
                                if (hasActiveFilter)
                                  TextButton(
                                    key: const Key('map_clear_filters_button'),
                                    onPressed: () {
                                      _searchController.clear();
                                      if (isHipHopMode) {
                                        controller.setCultureSpotFilter(null);
                                        controller.setTopDjsFocus(false);
                                        controller.setTopProducersFocus(false);
                                      } else {
                                        controller.clearIncidentFilters();
                                      }
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Reset filters',
                                      style: TextStyle(
                                        color: AppTheme.accentCyan,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _ScopePill(
                                    key: const Key('scope_pill_city'),
                                    label: 'City',
                                    selected: viewport.scope == MapScope.city,
                                    icon: Icons.location_city_rounded,
                                    onTap: () =>
                                        controller.setScope(MapScope.city),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _ScopePill(
                                    key: const Key('scope_pill_area'),
                                    label: 'My Area (5 mi)',
                                    selected: viewport.scope == MapScope.area,
                                    icon: Icons.my_location_rounded,
                                    onTap: () =>
                                        controller.setScope(MapScope.area),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _ScopePill(
                                    key: const Key('scope_pill_state'),
                                    label: 'State',
                                    selected: viewport.scope == MapScope.state,
                                    icon: Icons.map_outlined,
                                    onTap: () =>
                                        controller.setScope(MapScope.state),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // 2. City Quick-Jump Presets (Top 10 Hip-Hop Cities)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                _SectionLabel(
                                  'TOP 10 HIP-HOP CITIES (${filteredCities.length})',
                                ),
                                SizedBox(
                                  width: 136,
                                  height: 26,
                                  child: TextField(
                                    key: const Key('city_preset_filter_field'),
                                    controller: _cityFilterController,
                                    onChanged: (String value) {
                                      setState(() {
                                        _cityFilter = value;
                                      });
                                    },
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 11,
                                    ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      filled: true,
                                      fillColor: AppTheme.surfaceElevated,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      hintText: 'Filter cities...',
                                      hintStyle: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 10.5,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: AppTheme.borderSubtle,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: AppTheme.borderSubtle,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: AppTheme.accentCyan,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 30,
                              child: filteredCities.isEmpty
                                  ? const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'No matching city preset',
                                        style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: filteredCities.length,
                                      separatorBuilder:
                                          (BuildContext context, int index) =>
                                              const SizedBox(width: 6),
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                        final preset = filteredCities[index];
                                        final isSelected = preset.citySlug ==
                                            viewport.activeCitySlug;
                                        return InkWell(
                                          key: Key(
                                            'city_preset_${preset.citySlug}',
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          onTap: () {
                                            _searchController.clear();
                                            controller.selectCityPreset(preset);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? AppTheme.accentCyan
                                                      .withValues(alpha: 0.18)
                                                  : AppTheme.surfaceElevated,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: isSelected
                                                    ? AppTheme.accentCyan
                                                    : AppTheme.borderSubtle,
                                              ),
                                            ),
                                            child: Text(
                                              preset.displayLabel,
                                              style: TextStyle(
                                                color: isSelected
                                                    ? AppTheme.accentCyan
                                                    : AppTheme.textSecondary,
                                                fontSize: 11.5,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                            const SizedBox(height: 12),

                            // 3. Crime Incident Filters (ONLY on Crime tab)
                            if (!isHipHopMode) ...<Widget>[
                              const _SectionLabel('INCIDENT FILTERS'),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: <Widget>[
                                  _PanelChip(
                                    key: const Key('filter_category_all'),
                                    label: 'All',
                                    selected: viewport.selectedCategory == null &&
                                        !viewport.highSeverityOnly &&
                                        !viewport.showMugshotsOnly &&
                                        !viewport.showSavedOnly,
                                    activeColor: AppTheme.accentCyan,
                                    onTap: controller.clearIncidentFilters,
                                  ),
                                  _PanelChip(
                                    key: const Key('filter_category_violent'),
                                    label: 'Violent',
                                    selected: viewport.selectedCategory ==
                                        IncidentCategory.violent,
                                    activeColor: AppTheme.accentCrimson,
                                    onTap: () => controller.setCategoryFilter(
                                      viewport.selectedCategory ==
                                              IncidentCategory.violent
                                          ? null
                                          : IncidentCategory.violent,
                                    ),
                                  ),
                                  _PanelChip(
                                    key: const Key('filter_category_property'),
                                    label: 'Property',
                                    selected: viewport.selectedCategory ==
                                        IncidentCategory.property,
                                    activeColor: AppTheme.accentAmber,
                                    onTap: () => controller.setCategoryFilter(
                                      viewport.selectedCategory ==
                                              IncidentCategory.property
                                          ? null
                                          : IncidentCategory.property,
                                    ),
                                  ),
                                  _PanelChip(
                                    key: const Key('filter_category_traffic'),
                                    label: 'Traffic / DUI',
                                    selected: viewport.selectedCategory ==
                                        IncidentCategory.trafficDui,
                                    activeColor: AppTheme.accentCyan,
                                    onTap: () => controller.setCategoryFilter(
                                      viewport.selectedCategory ==
                                              IncidentCategory.trafficDui
                                          ? null
                                          : IncidentCategory.trafficDui,
                                    ),
                                  ),
                                  _PanelChip(
                                    key: const Key('filter_high_severity_only'),
                                    label: 'High & Critical',
                                    selected: viewport.highSeverityOnly,
                                    activeColor: AppTheme.accentCrimson,
                                    onTap: controller.toggleHighSeverityOnly,
                                  ),
                                  _PanelChip(
                                    key: const Key('filter_mugshots_only'),
                                    label: 'Booking Photos Only',
                                    icon: Icons.badge_outlined,
                                    selected: viewport.showMugshotsOnly,
                                    activeColor: AppTheme.accentCrimson,
                                    onTap: controller.toggleMugshotsOnly,
                                  ),
                                  _PanelChip(
                                    key: const Key('filter_saved_only'),
                                    label: 'Saved Only',
                                    icon: Icons.bookmark_rounded,
                                    selected: viewport.showSavedOnly,
                                    activeColor: AppTheme.accentAmber,
                                    onTap: controller.toggleSavedOnly,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],

                            // 4. Map Layers & View Controls (strictly scoped to active tab)
                            const _SectionLabel('MAP LAYERS & VIEW'),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: <Widget>[
                                if (isHipHopMode) ...<Widget>[
                                  _PanelChip(
                                    key: const Key('layer_toggle_memorials'),
                                    label: 'Memorials',
                                    icon: Icons.auto_stories_rounded,
                                    selected: viewport.showMemorialsLayer,
                                    activeColor: AppTheme.accentAmber,
                                    onTap: controller.toggleMemorialsLayer,
                                  ),
                                  _PanelChip(
                                    key: const Key('layer_toggle_creator_pins'),
                                    label: 'Indie Streams',
                                    icon: Icons.podcasts_rounded,
                                    selected: viewport.showCreatorPinsLayer,
                                    activeColor: const Color(0xFFEC4899),
                                    onTap: controller.toggleCreatorPinsLayer,
                                  ),
                                ] else ...<Widget>[
                                  _PanelChip(
                                    key: const Key('layer_toggle_incidents'),
                                    label: 'Incidents',
                                    icon: Icons.warning_amber_rounded,
                                    selected: viewport.showIncidentsLayer,
                                    activeColor: AppTheme.accentCrimson,
                                    onTap: controller.toggleIncidentsLayer,
                                  ),
                                  _PanelChip(
                                    key: const Key('layer_toggle_cameras'),
                                    label: 'Civic Cameras',
                                    icon: Icons.videocam_outlined,
                                    selected: viewport.showCamerasLayer,
                                    activeColor: AppTheme.accentCyan,
                                    onTap: controller.toggleCamerasLayer,
                                  ),
                                  _PanelChip(
                                    key: const Key('layer_toggle_territories'),
                                    label: 'Historical Zones',
                                    icon: Icons.layers_outlined,
                                    selected: viewport.showTerritoriesLayer,
                                    activeColor: AppTheme.accentAmber,
                                    onTap: controller.toggleTerritoriesLayer,
                                  ),
                                  _PanelChip(
                                    key: const Key('layer_toggle_density'),
                                    label: 'Density',
                                    icon: Icons.blur_circular_rounded,
                                    selected: viewport.showResidentialDensityLayer,
                                    activeColor: AppTheme.accentPurple,
                                    onTap:
                                        controller.toggleResidentialDensityLayer,
                                  ),
                                ],
                                _PanelChip(
                                  key: const Key('layer_toggle_live_pins'),
                                  label: 'Live Pins',
                                  icon: Icons.forum_rounded,
                                  selected: viewport.showLivePinsLayer,
                                  activeColor: const Color(0xFFF97316),
                                  onTap: controller.toggleLivePinsLayer,
                                ),
                                _PanelChip(
                                  key: const Key('layer_toggle_follow'),
                                  label: 'Follow',
                                  icon: Icons.navigation_rounded,
                                  selected: viewport.carFollowMode,
                                  activeColor: AppTheme.accentEmerald,
                                  onTap: controller.toggleCarFollowMode,
                                ),
                                _PanelChip(
                                  key: const Key('layer_toggle_tilt3d'),
                                  label: '3D Tilt',
                                  icon: Icons.view_in_ar_rounded,
                                  selected: isTilted3d,
                                  activeColor: AppTheme.accentCyan,
                                  onTap: controller.toggleTilt3d,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // 5. Auto-Fade & Proximity Reveal Overrides
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const _SectionLabel('AUTO-FADE & PROXIMITY'),
                                Text(
                                  viewport.introRevealActive
                                      ? '30s intro reveal active'
                                      : 'Proximity reveal active',
                                  key: const Key('map_autofade_status_label'),
                                  style: TextStyle(
                                    color: viewport.introRevealActive
                                        ? AppTheme.accentCyan
                                        : AppTheme.textSecondary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (!isHipHopMode)
                              _AlwaysOnToggleRow(
                                switchKey:
                                    const Key('switch_cameras_always_on'),
                                icon: Icons.videocam_rounded,
                                accent: AppTheme.accentCyan,
                                title: 'Cameras: Always On',
                                subtitle:
                                    'Keep all public cameras visible after 30s fade',
                                value: viewport.camerasAlwaysOn,
                                onChanged: controller.setCamerasAlwaysOn,
                              )
                            else
                              _AlwaysOnToggleRow(
                                switchKey:
                                    const Key('switch_memorials_always_on'),
                                icon: Icons.auto_stories_rounded,
                                accent: AppTheme.accentAmber,
                                title: 'Memorials: Always On',
                                subtitle:
                                    'Keep all Hip-Hop memorials visible after 30s fade',
                                value: viewport.memorialsAlwaysOn,
                                onChanged: controller.setMemorialsAlwaysOn,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapCategoryTwoTabBar extends StatelessWidget {
  const _MapCategoryTwoTabBar({
    required this.activeMode,
    required this.onSelectMode,
  });

  final MapCategoryMode activeMode;
  final ValueChanged<MapCategoryMode> onSelectMode;

  @override
  Widget build(BuildContext context) {
    final isHipHop = activeMode == MapCategoryMode.hipHop;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          key: const Key('map_category_two_tab_bar'),
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xE00B1220),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: (isHipHop
                      ? const Color(0xFFF59E0B)
                      : AppTheme.accentCrimson)
                  .withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _TwoTabSegment(
                  key: const Key('map_tab_hiphop'),
                  label: 'HipHop',
                  icon: Icons.music_note_rounded,
                  selected: isHipHop,
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF10B981), Color(0xFFF59E0B)],
                  ),
                  selectedTextColor: const Color(0xFF06131F),
                  onTap: () => onSelectMode(MapCategoryMode.hipHop),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _TwoTabSegment(
                  key: const Key('map_tab_crime'),
                  label: 'Crime',
                  icon: Icons.local_police_rounded,
                  selected: !isHipHop,
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFFEF4444), Color(0xFFDC2626)],
                  ),
                  selectedTextColor: Colors.white,
                  onTap: () => onSelectMode(MapCategoryMode.crime),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TwoTabSegment extends StatelessWidget {
  const _TwoTabSegment({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.gradient,
    required this.selectedTextColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final LinearGradient gradient;
  final Color selectedTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected ? gradient : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: selected ? selectedTextColor : AppTheme.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? selectedTextColor : AppTheme.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CultureSpotFilterStrip extends StatelessWidget {
  const _CultureSpotFilterStrip({
    required this.activeFilter,
    required this.showTopDjsFocus,
    required this.showTopProducersFocus,
    required this.onSelectFilter,
    required this.onToggleTopDjs,
    required this.onToggleTopProducers,
  });

  final CultureSpotCategory? activeFilter;
  final bool showTopDjsFocus;
  final bool showTopProducersFocus;
  final ValueChanged<CultureSpotCategory?> onSelectFilter;
  final VoidCallback onToggleTopDjs;
  final VoidCallback onToggleTopProducers;

  static String _chipLabel(CultureSpotCategory category) => switch (category) {
        CultureSpotCategory.studio => 'Studios',
        CultureSpotCategory.label => 'Labels',
        CultureSpotCategory.mediaRadioPodcast => 'Media/Radio',
        CultureSpotCategory.venueClub => 'Venues/Clubs',
        CultureSpotCategory.streetwear => 'Streetwear',
      };

  static IconData _chipIcon(CultureSpotCategory category) => switch (category) {
        CultureSpotCategory.studio => Icons.mic_rounded,
        CultureSpotCategory.label => Icons.album_rounded,
        CultureSpotCategory.mediaRadioPodcast => Icons.podcasts_rounded,
        CultureSpotCategory.venueClub => Icons.nightlife_rounded,
        CultureSpotCategory.streetwear => Icons.checkroom_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('culture_spot_filter_strip'),
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _CultureFilterPill(
            key: const Key('culture_filter_all'),
            label: 'All',
            icon: Icons.explore_rounded,
            accent: const Color(0xFFF59E0B),
            selected: activeFilter == null &&
                !showTopDjsFocus &&
                !showTopProducersFocus,
            onTap: () => onSelectFilter(null),
          ),
          const SizedBox(width: 6),
          _TopDjsFilterPill(
            key: const ValueKey<String>('map_chip_top_djs'),
            selected: showTopDjsFocus,
            onTap: onToggleTopDjs,
          ),
          const SizedBox(width: 6),
          _TopProducersFilterPill(
            key: const ValueKey<String>('map_chip_top_producers'),
            selected: showTopProducersFocus,
            onTap: onToggleTopProducers,
          ),
          const SizedBox(width: 6),
          for (final category in CultureSpotCategory.values) ...<Widget>[
            _CultureFilterPill(
              key: Key('culture_filter_${category.wireValue}'),
              label: _chipLabel(category),
              icon: _chipIcon(category),
              accent: Color(category.accentArgb),
              selected: !showTopDjsFocus &&
                  !showTopProducersFocus &&
                  activeFilter == category,
              onTap: () => onSelectFilter(
                activeFilter == category ? null : category,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _TopProducersFilterPill extends StatelessWidget {
  const _TopProducersFilterPill({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  static const Color _amber = Color(0xFFF59E0B);
  static const Color _orange = Color(0xFFFB923C);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: <Color>[_amber, _orange])
                : null,
            color: selected ? null : const Color(0xD90E1624),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFFFDE68A) : _amber.withValues(alpha: 0.68),
              width: selected ? 1.2 : 1.0,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: _amber.withValues(alpha: 0.55),
                      blurRadius: 10,
                      spreadRadius: 0.5,
                    ),
                    BoxShadow(
                      color: _orange.withValues(alpha: 0.35),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.piano_rounded,
                size: 13.5,
                color: selected ? const Color(0xFF06131F) : _amber,
              ),
              const SizedBox(width: 4),
              Text(
                'Top 20 Producers',
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF06131F)
                      : AppTheme.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CrimeQuickFilterStrip extends StatelessWidget {
  const _CrimeQuickFilterStrip({
    required this.showMugshotsOnly,
    required this.liveMugshotCount,
    required this.onSelectAll,
    required this.onToggleMugshotsOnly,
  });

  final bool showMugshotsOnly;
  final int liveMugshotCount;
  final VoidCallback onSelectAll;
  final VoidCallback onToggleMugshotsOnly;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey<String>('crime_quick_filter_strip'),
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _CrimeAllFilterPill(
            key: const ValueKey<String>('crime_chip_all'),
            selected: !showMugshotsOnly,
            onTap: onSelectAll,
          ),
          const SizedBox(width: 6),
          _CrimeMugshotsOnlyPill(
            key: const ValueKey<String>('crime_chip_mugshots_only'),
            selected: showMugshotsOnly,
            onTap: onToggleMugshotsOnly,
          ),
          const SizedBox(width: 6),
          _CrimeLiveSyncPill(
            key: const ValueKey<String>('crime_live_sync_pill'),
            liveMugshotCount: liveMugshotCount,
          ),
        ],
      ),
    );
  }
}

class _CrimeAllFilterPill extends StatelessWidget {
  const _CrimeAllFilterPill({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppTheme.accentCrimson.withValues(alpha: 0.92)
          : const Color(0xD90E1624),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? const Color(0xFFFCA5A5)
                  : AppTheme.accentCrimson.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.local_police_rounded,
                size: 13,
                color: selected ? Colors.white : AppTheme.accentCrimson,
              ),
              const SizedBox(width: 4),
              Text(
                'All Arrests & Crime',
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CrimeMugshotsOnlyPill extends StatelessWidget {
  const _CrimeMugshotsOnlyPill({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  static const Color _crimson = Color(0xFFEF4444);
  static const Color _amber = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: <Color>[_crimson, _amber])
                : null,
            color: selected ? null : const Color(0xD90E1624),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? _amber : _crimson.withValues(alpha: 0.65),
              width: selected ? 1.2 : 1.0,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: _crimson.withValues(alpha: 0.55),
                      blurRadius: 10,
                      spreadRadius: 0.5,
                    ),
                    BoxShadow(
                      color: _amber.withValues(alpha: 0.35),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.badge_rounded,
                size: 13.5,
                color: selected ? Colors.white : _amber,
              ),
              const SizedBox(width: 4),
              Text(
                'Mugshots Only',
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CrimeLiveSyncPill extends StatefulWidget {
  const _CrimeLiveSyncPill({
    super.key,
    required this.liveMugshotCount,
  });

  final int liveMugshotCount;

  @override
  State<_CrimeLiveSyncPill> createState() => _CrimeLiveSyncPillState();
}

class _CrimeLiveSyncPillState extends State<_CrimeLiveSyncPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncPulse();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  void _syncPulse() {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final allowInfinite =
        !disableAnimations && WidgetsBinding.instance is WidgetsFlutterBinding;
    if (!allowInfinite) {
      if (_pulseController.isAnimating) _pulseController.stop();
      _pulseController.value = 1.0;
      return;
    }
    if (!_pulseController.isAnimating) {
      unawaited(_pulseController.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const emerald = AppTheme.accentEmerald;
    return Tooltip(
      message:
          'Official public arrest & booking feeds refresh every 15 minutes '
          '(${widget.liveMugshotCount} verified mugshots in view)',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xD90B1A19),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: emerald.withValues(alpha: 0.65)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FadeTransition(
              opacity: Tween<double>(begin: 0.35, end: 1.0)
                  .animate(_pulseController),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: emerald,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: emerald.withValues(alpha: 0.8),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            const Text(
              'Live • 15m Sync',
              style: TextStyle(
                color: emerald,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
            if (widget.liveMugshotCount > 0) ...<Widget>[
              const SizedBox(width: 5),
              Container(
                key: const ValueKey<String>('crime_live_mugshot_count_badge'),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: emerald.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.liveMugshotCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopDjsFilterPill extends StatelessWidget {
  const _TopDjsFilterPill({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  static const Color _violet = Color(0xFF8B5CF6);
  static const Color _cyan = Color(0xFF06B6D4);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: <Color>[_violet, _cyan])
                : null,
            color: selected ? null : const Color(0xD90E1624),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? _cyan : _violet.withValues(alpha: 0.65),
              width: selected ? 1.2 : 1.0,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: _violet.withValues(alpha: 0.55),
                      blurRadius: 10,
                      spreadRadius: 0.5,
                    ),
                    BoxShadow(
                      color: _cyan.withValues(alpha: 0.35),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.headphones_rounded,
                size: 13.5,
                color: selected ? Colors.white : _cyan,
              ),
              const SizedBox(width: 4),
              Text(
                'Top 20 DJs',
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CultureFilterPill extends StatelessWidget {
  const _CultureFilterPill({
    super.key,
    required this.label,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? accent.withValues(alpha: 0.92)
          : const Color(0xD90E1624),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? accent : accent.withValues(alpha: 0.40),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 13,
                color: selected ? const Color(0xFF06131F) : accent,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF06131F)
                      : AppTheme.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.9,
      ),
    );
  }
}

class _PanelChip extends StatelessWidget {
  const _PanelChip({
    super.key,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.22)
              : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeColor : AppTheme.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: 13,
                color: selected ? activeColor : AppTheme.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopePill extends StatelessWidget {
  const _ScopePill({
    super.key,
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.accentCyan : AppTheme.surfaceElevated,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppTheme.accentCyan : AppTheme.borderSubtle,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? const Color(0xFF06131F)
                    : AppTheme.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? const Color(0xFF06131F)
                        : AppTheme.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlwaysOnToggleRow extends StatelessWidget {
  const _AlwaysOnToggleRow({
    required this.switchKey,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: value
            ? accent.withValues(alpha: 0.12)
            : AppTheme.surfaceElevated.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? accent.withValues(alpha: 0.6) : AppTheme.borderSubtle,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 16,
            color: value ? accent : AppTheme.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            key: switchKey,
            value: value,
            activeTrackColor: accent.withValues(alpha: 0.45),
            activeThumbColor: accent,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
