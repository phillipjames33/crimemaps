import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../community/domain/community_models.dart';
import '../../../community/presentation/community_controller.dart';
import '../../../community/presentation/creator_pin_detail_sheet.dart';
import '../../../community/presentation/widgets/live_pin_detail_card.dart';
import '../../../community/presentation/widgets/live_pin_share_sheet.dart';
import '../../../culture_spots/domain/culture_spot_model.dart';
import '../../../culture_spots/domain/spot_sponsorship_lead.dart';
import '../../../culture_spots/presentation/spot_sponsorship_sheet.dart';
import '../../../incidents/domain/incident_model.dart';
import '../../../incidents/presentation/widgets/incident_detail_sheet.dart';
import '../../../memorials/data/curated_memorial_repository.dart';
import '../../../memorials/domain/memorial_model.dart';
import '../../../memorials/presentation/widgets/memorial_detail_sheet.dart';
import '../../../roots_streams/domain/roots_models.dart';
import '../../../roots_streams/presentation/widgets/roots_theme_tokens.dart';
import '../../../top_djs/domain/hiphop_dj_model.dart';
import '../../../top_producers/domain/hiphop_producer_model.dart';
import '../../domain/decluttered_pin_feed.dart';

/// Presentation-only category styling tokens matching the Hero Pin color
/// schemes.
extension HeroPinCategoryStyle on HeroPinCategory {
  Color get accent => Color(accentArgb);
  Color get secondary => Color(secondaryArgb);

  IconData get icon => switch (this) {
        HeroPinCategory.liveCrime => Icons.local_police_rounded,
        HeroPinCategory.hipHopMemorial => Icons.star_rounded,
        HeroPinCategory.indieStream => Icons.graphic_eq_rounded,
        HeroPinCategory.livePins => Icons.sensors_rounded,
        HeroPinCategory.cityLegends => Icons.account_tree_rounded,
        HeroPinCategory.cultureSpots => Icons.place_rounded,
        HeroPinCategory.topDjs => Icons.headphones_rounded,
        HeroPinCategory.topProducers => Icons.piano_rounded,
      };

  Gradient get ctaGradient => switch (this) {
        HeroPinCategory.liveCrime => const LinearGradient(
            colors: <Color>[Color(0xFFEF4444), Color(0xFFB91C1C)],
          ),
        HeroPinCategory.hipHopMemorial => const LinearGradient(
            colors: <Color>[Color(0xFFFDE68A), Color(0xFFF59E0B)],
          ),
        HeroPinCategory.indieStream => const LinearGradient(
            colors: <Color>[Color(0xFF22D3EE), Color(0xFFEC4899)],
          ),
        HeroPinCategory.livePins => const LinearGradient(
            colors: <Color>[Color(0xFFEF4444), Color(0xFFF59E0B)],
          ),
        HeroPinCategory.cityLegends => const LinearGradient(
            colors: <Color>[Color(0xFF10B981), Color(0xFFF59E0B)],
          ),
        HeroPinCategory.cultureSpots => const LinearGradient(
            colors: <Color>[Color(0xFFA855F7), Color(0xFF38BDF8)],
          ),
        HeroPinCategory.topDjs => const LinearGradient(
            colors: <Color>[Color(0xFF8B5CF6), Color(0xFF06B6D4)],
          ),
        HeroPinCategory.topProducers => const LinearGradient(
            colors: <Color>[Color(0xFFF59E0B), Color(0xFFFB923C)],
          ),
      };

  Color get ctaForeground => switch (this) {
        HeroPinCategory.hipHopMemorial ||
        HeroPinCategory.cityLegends ||
        HeroPinCategory.topProducers =>
          AppTheme.bgDark,
        HeroPinCategory.liveCrime ||
        HeroPinCategory.indieStream ||
        HeroPinCategory.livePins ||
        HeroPinCategory.cultureSpots ||
        HeroPinCategory.topDjs =>
          Colors.white,
      };
}

/// Full-screen dark obsidian TikTok-style vertical swipe-up feed for all 4
/// [HeroPinCategory] chronological stacks.
///
/// Each page embeds the category's full existing detail widget (`IncidentDetailSheet`,
/// `MemorialDetailSheet`, `CreatorPinDetailSheet`, or `LivePinDetailCard`) with
/// its own [ScrollController], preserving 100% of existing actions, real-time
/// community threads, and legal guardrails.
class VerticalPinFeedSheet extends ConsumerStatefulWidget {
  const VerticalPinFeedSheet({
    super.key,
    required this.category,
    required this.items,
    this.initialIndex = 0,
    this.onRequestRemoval,
    this.onUpgradeToPro,
    this.onNavigateIncident,
    this.onNavigateMemorial,
    this.onExploreArtistTree,
    this.onClaimLineage,
    this.onShareTop20Debate,
    this.onClaimCreatorSpot,
    this.onShareTop20DjDebate,
    this.onShowAllDjsOnMap,
    this.onOpenRootsArtist,
    this.onClaimProducerSpot,
    this.onShareTop20ProducerDebate,
    this.onShowAllProducersOnMap,
    this.scopeLabel,
  });

  final HeroPinCategory category;

  /// Already sorted newest-to-oldest, all matching [category].
  final List<HeroFeedItem> items;
  final int initialIndex;
  final void Function(Incident incident)? onRequestRemoval;
  final VoidCallback? onUpgradeToPro;
  final void Function(Incident incident)? onNavigateIncident;
  final void Function(HipHopMemorial memorial)? onNavigateMemorial;
  final void Function(RootsArtist artist)? onExploreArtistTree;
  final void Function(RootsArtist artist)? onClaimLineage;
  final FutureOr<void> Function(Top20DebateSharePayload payload)?
      onShareTop20Debate;
  final void Function(HipHopDj dj)? onClaimCreatorSpot;
  final FutureOr<void> Function(Top20DjDebateSharePayload payload)?
      onShareTop20DjDebate;
  final VoidCallback? onShowAllDjsOnMap;
  final void Function(String artistMbid)? onOpenRootsArtist;
  final void Function(HipHopProducer producer)? onClaimProducerSpot;
  final FutureOr<void> Function(Top20ProducerDebateSharePayload payload)?
      onShareTop20ProducerDebate;
  final VoidCallback? onShowAllProducersOnMap;
  final String? scopeLabel;

  /// Pushes the full-screen feed onto the root navigator.
  ///
  /// Returns `null` immediately without pushing a route when [items] is empty.
  /// When the user taps "Exact Location on Map", the route pops with the
  /// visible item's [ExactLocationFocus]; AFTER the pop completes,
  /// [onGoToExactLocation] is invoked exactly once and the same focus is
  /// returned. Closing via close button, back, pull-down, or Navigate returns
  /// `null` without calling [onGoToExactLocation].
  static Future<ExactLocationFocus?> show(
    BuildContext context, {
    required HeroPinCategory category,
    required List<HeroFeedItem> items,
    int initialIndex = 0,
    required void Function(ExactLocationFocus focus) onGoToExactLocation,
    void Function(Incident incident)? onRequestRemoval,
    VoidCallback? onUpgradeToPro,
    void Function(Incident incident)? onNavigateIncident,
    void Function(HipHopMemorial memorial)? onNavigateMemorial,
    void Function(RootsArtist artist)? onExploreArtistTree,
    void Function(RootsArtist artist)? onClaimLineage,
    FutureOr<void> Function(Top20DebateSharePayload payload)?
        onShareTop20Debate,
    void Function(HipHopDj dj)? onClaimCreatorSpot,
    FutureOr<void> Function(Top20DjDebateSharePayload payload)?
        onShareTop20DjDebate,
    VoidCallback? onShowAllDjsOnMap,
    void Function(String artistMbid)? onOpenRootsArtist,
    void Function(HipHopProducer producer)? onClaimProducerSpot,
    FutureOr<void> Function(Top20ProducerDebateSharePayload payload)?
        onShareTop20ProducerDebate,
    VoidCallback? onShowAllProducersOnMap,
    String? scopeLabel,
  }) async {
    if (items.isEmpty) return null;
    assert(
      items.every((HeroFeedItem item) => item.category == category),
      'Every item in VerticalPinFeedSheet must match category $category.',
    );

    final int clampedIndex = initialIndex.clamp(0, items.length - 1);
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final ExactLocationFocus? focus =
        await Navigator.of(context, rootNavigator: true)
            .push<ExactLocationFocus>(
      PageRouteBuilder<ExactLocationFocus>(
        opaque: false,
        barrierColor: const Color(0x99000000),
        transitionDuration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 280),
        reverseTransitionDuration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 220),
        pageBuilder: (
          BuildContext routeContext,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return VerticalPinFeedSheet(
            category: category,
            items: items,
            initialIndex: clampedIndex,
            onRequestRemoval: onRequestRemoval,
            onUpgradeToPro: onUpgradeToPro,
            onNavigateIncident: onNavigateIncident,
            onNavigateMemorial: onNavigateMemorial,
            onExploreArtistTree: onExploreArtistTree,
            onClaimLineage: onClaimLineage,
            onShareTop20Debate: onShareTop20Debate,
            onClaimCreatorSpot: onClaimCreatorSpot,
            onShareTop20DjDebate: onShareTop20DjDebate,
            onShowAllDjsOnMap: onShowAllDjsOnMap,
            onOpenRootsArtist: onOpenRootsArtist,
            onClaimProducerSpot: onClaimProducerSpot,
            onShareTop20ProducerDebate: onShareTop20ProducerDebate,
            onShowAllProducersOnMap: onShowAllProducersOnMap,
            scopeLabel: scopeLabel,
          );
        },
        transitionsBuilder: (
          BuildContext routeContext,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          if (disableAnimations) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );

    if (focus != null) {
      onGoToExactLocation(focus);
    }
    return focus;
  }

  @override
  ConsumerState<VerticalPinFeedSheet> createState() =>
      _VerticalPinFeedSheetState();
}

class _PullGate {
  bool isPulling = false;
}

class _VerticalPinFeedSheetState extends ConsumerState<VerticalPinFeedSheet>
    with TickerProviderStateMixin {
  static const double _commitFraction = 0.14;
  static const double _commitMinPx = 36.0;
  static const double _commitVelocityPxPerSec = 420.0;
  static const double _closeFraction = 0.22;
  static const double _closeVelocityPxPerSec = 780.0;
  static const double _lastPageRubberFactor = 0.35;
  static const double _closeDragFactor = 0.6;
  DateTime? _lastWheelPageSwitch;

  late List<HeroFeedItem> _items;
  late int _currentIndex;
  late PageController _pageController;
  final Map<int, ScrollController> _pageScrollControllers =
      <int, ScrollController>{};
  final _PullGate _pullGate = _PullGate();

  int _pullStartPage = 0;
  int _pullDirection = 0; // +1 forward (next), -1 backward (prev/close)
  double _pullOffset = 0.0; // >0 = dragging up (forward), <0 = dragging down
  double _dismissTranslateY = 0.0;
  bool _thresholdHapticFired = false;
  bool _isAnimatingPage = false;
  bool _isZoneDragging = false;
  VelocityTracker? _velocityTracker;

  bool _showSwipeHint = false;
  Timer? _swipeHintTimer;
  bool _atBottomEdge = false;
  bool _caughtUpVisible = false;
  bool _closingOnEmpty = false;
  final Set<String> _prefetchedIds = <String>{};

  late final AnimationController _dotPulseController;
  late final AnimationController _hintBounceController;
  final FocusNode _shortcutsFocusNode = FocusNode(
    debugLabel: 'vertical_pin_feed_shortcuts',
  );

  @override
  void initState() {
    super.initState();
    assert(
      widget.items.every(
        (HeroFeedItem item) => item.category == widget.category,
      ),
      'Every item in VerticalPinFeedSheet must match category ${widget.category}.',
    );
    _items = List<HeroFeedItem>.of(widget.items);
    _currentIndex =
        _items.isEmpty ? 0 : widget.initialIndex.clamp(0, _items.length - 1);
    _pageController = PageController(initialPage: _currentIndex);

    _dotPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _hintBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    if (_currentIndex == 0 && _items.length > 1) {
      _showSwipeHint = true;
      _swipeHintTimer = Timer(const Duration(seconds: 6), () {
        if (!mounted || !_showSwipeHint) return;
        setState(() => _showSwipeHint = false);
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncAmbientAnimations();
      _prefetchNextMedia();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAmbientAnimations();
  }

  @override
  void didUpdateWidget(covariant VerticalPinFeedSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _items = List<HeroFeedItem>.of(widget.items);
      if (_items.isNotEmpty) {
        _currentIndex = _currentIndex.clamp(0, _items.length - 1);
      } else {
        _currentIndex = 0;
      }
    }
  }

  @override
  void dispose() {
    _swipeHintTimer?.cancel();
    _dotPulseController.dispose();
    _hintBounceController.dispose();
    _pageController.dispose();
    _shortcutsFocusNode.dispose();
    super.dispose();
  }

  bool get _disableAnimations =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  bool get _allowInfiniteAmbientAnimations =>
      !_disableAnimations && WidgetsBinding.instance is WidgetsFlutterBinding;

  void _syncAmbientAnimations() {
    if (!mounted) return;
    if (!_allowInfiniteAmbientAnimations) {
      if (_dotPulseController.isAnimating) _dotPulseController.stop();
      if (_hintBounceController.isAnimating) _hintBounceController.stop();
      _dotPulseController.value = 1.0;
      _hintBounceController.value = 0.0;
      return;
    }
    if (!_dotPulseController.isAnimating) {
      unawaited(_dotPulseController.repeat(reverse: true));
    }
    if (_showSwipeHint && !_hintBounceController.isAnimating) {
      unawaited(_hintBounceController.repeat(reverse: true));
    } else if (!_showSwipeHint && _hintBounceController.isAnimating) {
      _hintBounceController.stop();
    }
  }

  void _dismissSwipeHint() {
    if (!_showSwipeHint) return;
    _swipeHintTimer?.cancel();
    setState(() => _showSwipeHint = false);
    _hintBounceController.stop();
  }

  void _registerPageController(int index, ScrollController controller) {
    _pageScrollControllers[index] = controller;
  }

  void _unregisterPageController(int index, ScrollController controller) {
    if (_pageScrollControllers[index] == controller) {
      _pageScrollControllers.remove(index);
    }
  }

  bool _isEditingText() {
    final FocusNode? focus = FocusManager.instance.primaryFocus;
    final BuildContext? focusCtx = focus?.context;
    if (focusCtx == null) return false;
    if (focusCtx.widget is EditableText) return true;
    return focusCtx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _isKeyboardOrEditorActive(BuildContext context) {
    final double bottomInset = MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0;
    return bottomInset > 0 || _isEditingText();
  }

  double _viewportExtent() {
    if (_pageController.hasClients &&
        _pageController.position.hasViewportDimension) {
      final double dim = _pageController.position.viewportDimension;
      if (dim > 0) return dim;
    }
    return MediaQuery.sizeOf(context).height;
  }

  void _prefetchNextMedia() {
    if (!mounted) return;
    final int nextIndex = _currentIndex + 1;
    if (nextIndex >= _items.length) return;
    final HeroFeedItem nextItem = _items[nextIndex];
    if (!_prefetchedIds.add(nextItem.id)) return;

    ImageProvider<Object>? provider;
    switch (nextItem) {
      case IncidentFeedItem(:final Incident incident):
        final offender = incident.allegedOffender;
        final raw = offender != null && !offender.redacted
            ? (offender.bookingPhotoUrl ?? '').trim()
            : '';
        if (raw.isNotEmpty) {
          final resolved = AppEnv.resolveMugshotImageUrl(raw, forceProxy: true);
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        }
      case MemorialFeedItem(:final HipHopMemorial memorial):
        final portrait = memorial.portraitUrl.trim();
        if (portrait.startsWith('http://') || portrait.startsWith('https://')) {
          final resolved =
              ArtistPortraitAvatar.resolveDisplayUrl(portrait) ?? portrait;
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        } else if (portrait.isNotEmpty) {
          provider = AssetImage(portrait);
        }
      case TrackFeedItem(:final track):
        final cover = track.coverArtUrl.trim();
        if (cover.isNotEmpty) {
          provider = kIsWeb
              ? NetworkImage(cover)
              : CachedNetworkImageProvider(cover);
        }
      case LivePinFeedItem(:final LivePin pin):
        final raw = (!pin.isRedacted ? (pin.previewImageUrl ?? '') : '').trim();
        if (raw.isNotEmpty) {
          final resolved = AppEnv.resolveMugshotImageUrl(raw, forceProxy: true);
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        }
      case LegendFeedItem(:final RootsArtist artist):
        final resolved = ArtistPortraitAvatar.resolveDisplayUrl(artist.imageUrl);
        if (resolved != null && resolved.isNotEmpty) {
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        }
      case CultureSpotFeedItem(:final CultureSpot spot):
        final resolved = ArtistPortraitAvatar.resolveDisplayUrl(spot.imageUrl);
        if (resolved != null && resolved.isNotEmpty) {
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        }
      case DjFeedItem(:final HipHopDj dj):
        final resolved = ArtistPortraitAvatar.resolveDisplayUrl(dj.imageUrl);
        if (resolved != null && resolved.isNotEmpty) {
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        }
      case ProducerFeedItem(:final HipHopProducer producer):
        final resolved =
            ArtistPortraitAvatar.resolveDisplayUrl(producer.imageUrl);
        if (resolved != null && resolved.isNotEmpty) {
          provider = kIsWeb
              ? NetworkImage(resolved)
              : CachedNetworkImageProvider(resolved);
        }
    }

    if (provider != null) {
      unawaited(
        precacheImage(
          provider,
          context,
          onError: (Object _, StackTrace? _) {},
        ),
      );
    }
  }

  void _applyBlockedFilter(Set<String> blockedIds) {
    if (widget.category != HeroPinCategory.livePins || blockedIds.isEmpty) {
      return;
    }
    final List<String> removedNames = <String>[];
    final List<HeroFeedItem> remaining = <HeroFeedItem>[];
    for (final HeroFeedItem item in _items) {
      if (item is LivePinFeedItem && blockedIds.contains(item.pin.creatorUid)) {
        removedNames.add(item.pin.creatorName);
      } else {
        remaining.add(item);
      }
    }
    if (removedNames.isEmpty) return;

    if (remaining.isEmpty) {
      if (!_closingOnEmpty) {
        _closingOnEmpty = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).pop<ExactLocationFocus?>(null);
          }
        });
      }
      return;
    }

    final int nextIndex = _currentIndex.clamp(0, remaining.length - 1);
    setState(() {
      _items = remaining;
      _currentIndex = nextIndex;
      _atBottomEdge = false;
      _caughtUpVisible = false;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(nextIndex);
    }
    final String blockedLabel = removedNames.first.trim().isNotEmpty
        ? removedNames.first.trim()
        : 'user';
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text('Blocked $blockedLabel. Their posts are hidden.'),
        ),
      );
  }

  Future<void> _goToPage(
    int targetIndex, {
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeOutCubic,
  }) async {
    if (_items.isEmpty) return;
    final int clamped = targetIndex.clamp(0, _items.length - 1);
    _dismissSwipeHint();
    setState(() {
      _pullGate.isPulling = false;
      _pullDirection = 0;
      _pullOffset = 0.0;
      _dismissTranslateY = 0.0;
      _thresholdHapticFired = false;
      _caughtUpVisible = false;
      _atBottomEdge = false;
      _currentIndex = clamped;
    });

    if (_pageController.hasClients) {
      if (_disableAnimations) {
        _pageController.jumpToPage(clamped);
      } else {
        _isAnimatingPage = true;
        try {
          await _pageController.animateToPage(
            clamped,
            duration: duration,
            curve: curve,
          );
        } finally {
          _isAnimatingPage = false;
        }
      }
    }

    unawaited(HapticFeedback.selectionClick());
    final HeroFeedItem item = _items[clamped];
    if (mounted) {
      final view = View.maybeOf(context);
      if (view != null) {
        unawaited(
          SemanticsService.sendAnnouncement(
            view,
            '${item.title}, ${clamped + 1} of ${_items.length}',
            Directionality.of(context),
          ),
        );
      }
      _prefetchNextMedia();
    }
  }

  void _handleRailPrev() {
    if (_currentIndex <= 0) return;
    _dismissSwipeHint();
    unawaited(_goToPage(_currentIndex - 1));
  }

  void _handleRailNext() {
    _dismissSwipeHint();
    if (_currentIndex >= _items.length - 1) {
      setState(() => _caughtUpVisible = true);
      return;
    }
    unawaited(_goToPage(_currentIndex + 1));
  }

  void _handleHudPillTap() {
    final ScrollController? controller = _pageScrollControllers[_currentIndex];
    if (controller == null || !controller.hasClients) return;
    if (_disableAnimations) {
      controller.jumpTo(0.0);
    } else {
      unawaited(
        controller.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _handleRailComments() {
    final ScrollController? controller = _pageScrollControllers[_currentIndex];
    if (controller == null || !controller.hasClients) return;
    final double target = controller.position.maxScrollExtent;
    if (_disableAnimations) {
      controller.jumpTo(target);
    } else {
      unawaited(
        controller.animateTo(
          target,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _handleRailShare() {
    if (_items.isEmpty) return;
    final HeroFeedItem current = _items[_currentIndex];
    switch (current) {
      case IncidentFeedItem(:final Incident incident):
        final offender = incident.allegedOffender;
        final previewUrl = (offender != null && !offender.redacted)
            ? offender.bookingPhotoUrl
            : null;
        unawaited(
          LivePinShareSheet.show(
            context,
            targetType: LivePinTargetType.incident,
            targetId: incident.id,
            title: incident.title,
            subtitle:
                '${incident.address} • ${incident.cityName}, ${incident.stateCode}',
            cityKey: incident.citySlug,
            lat: incident.geo.latitude,
            lng: incident.geo.longitude,
            previewImageUrl: previewUrl,
          ),
        );
      case MemorialFeedItem(:final HipHopMemorial memorial):
        unawaited(
          LivePinShareSheet.show(
            context,
            targetType: LivePinTargetType.memorial,
            targetId: memorial.id,
            title: '${memorial.artistName} Memorial',
            subtitle: '${memorial.address} • ${memorial.landmarkName}',
            cityKey: memorial.citySlug,
            lat: memorial.latitude,
            lng: memorial.longitude,
            previewImageUrl: memorial.customPhotoUrl,
          ),
        );
      case TrackFeedItem(:final track, :final double lat, :final double lng):
        unawaited(
          LivePinShareSheet.show(
            context,
            targetType: LivePinTargetType.track,
            targetId: track.id,
            title: track.title,
            subtitle:
                '${track.artistName} • ${track.genre} • ${track.cityName}, ${track.stateCode}',
            cityKey: track.citySlug,
            lat: lat,
            lng: lng,
            previewImageUrl: track.coverArtUrl.trim().isNotEmpty
                ? track.coverArtUrl
                : null,
          ),
        );
      case LivePinFeedItem(:final LivePin pin):
        _showLivePinShareSheet(pin);
      case LegendFeedItem(:final RootsArtist artist):
        _showLegendShareSheet(artist);
      case CultureSpotFeedItem(:final CultureSpot spot):
        _showCultureSpotShareSheet(spot);
      case DjFeedItem(:final HipHopDj dj):
        unawaited(_shareTop20DjDebate(dj));
      case ProducerFeedItem(:final HipHopProducer producer):
        unawaited(_shareTop20ProducerDebate(producer));
    }
  }

  Future<void> _shareTop20ProducerDebate(HipHopProducer producer) async {
    final payload = buildTop20ProducerDebateSharePayload(
      citySlug: producer.citySlug,
      cityName: producer.cityName,
      producerName: producer.name,
      cityRank: producer.cityRank,
      neighborhood: producer.neighborhood,
    );
    final callback = widget.onShareTop20ProducerDebate;
    if (callback != null) {
      await callback(payload);
      return;
    }
    if (!mounted) return;
    await _ProducerDetailCard.showTop20ProducerDebateShareSheet(
      context,
      producer: producer,
      payload: payload,
    );
  }

  Future<void> _shareTop20DjDebate(HipHopDj dj) async {
    final payload = buildTop20DjDebateSharePayload(
      citySlug: dj.citySlug,
      cityName: dj.cityName,
      djName: dj.name,
      cityRank: dj.cityRank,
      neighborhood: dj.neighborhood,
    );
    final callback = widget.onShareTop20DjDebate;
    if (callback != null) {
      await callback(payload);
      return;
    }
    if (!mounted) return;
    await _DjDetailCard.showTop20DjDebateShareSheet(
      context,
      dj: dj,
      payload: payload,
    );
  }

  void _showCultureSpotShareSheet(CultureSpot spot) {
    final shareText =
        '${spot.name} (${spot.category.displayLabel}) • '
        '${spot.neighborhood}, ${spot.cityName}, ${spot.stateCode} — '
        '${spot.address} on HipHop Maps';
    unawaited(Clipboard.setData(ClipboardData(text: shareText)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied ${spot.name} details to clipboard.')),
      );
    }
  }

  void _showLegendShareSheet(RootsArtist artist) {
    final shareText =
        '${artist.name} (${artist.eraLabel}) • ${artist.originDisplay} — '
        'Explore their Hip-Hop family tree on HipHop Maps: '
        'https://hiphopmaps.com/app/#/roots/a/${artist.mbid}';
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppTheme.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext sheetContext) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Share ${artist.name} Family Tree',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${artist.eraLabel} • ${artist.originDisplay}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      unawaited(Clipboard.setData(ClipboardData(text: shareText)));
                      Navigator.of(sheetContext).pop();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Copied HipHop Family Tree link for ${artist.name}.',
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF06B6D4),
                      foregroundColor: AppTheme.bgDark,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text(
                      'Copy Family Tree Link',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showLivePinShareSheet(LivePin pin) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppTheme.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext sheetContext) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Share Live Updating Link',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pin.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: SelectableText(
                      pin.shareUrl,
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            unawaited(
                              LivePinShareHelper.copyLiveLink(
                                context,
                                shareUrl: pin.shareUrl,
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: const Text('Copy URL'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            unawaited(
                              LivePinShareHelper.shareViaSms(
                                context,
                                title: pin.title,
                                shareUrl: pin.shareUrl,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.textPrimary,
                            side: const BorderSide(
                              color: AppTheme.borderSubtle,
                            ),
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.sms_rounded, size: 17),
                          label: const Text('Text / SMS'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleExactLocationTap() {
    if (_items.isEmpty) return;
    unawaited(HapticFeedback.mediumImpact());
    final HeroFeedItem current = _items[_currentIndex];
    Navigator.of(context).pop<ExactLocationFocus>(
      current.toExactLocationFocus(_currentIndex),
    );
  }

  void _handleClose() {
    Navigator.of(context).pop<ExactLocationFocus?>(null);
  }

  // ---- Gesture / pull controller ------------------------------------------

  void _startPull({required int direction, required bool fromZone}) {
    _pullGate.isPulling = true;
    _pullStartPage = _currentIndex;
    _pullDirection = direction;
    _isZoneDragging = fromZone;
    _thresholdHapticFired = false;
  }

  void _updatePullDelta(double forwardDelta) {
    if (!_pullGate.isPulling || _isAnimatingPage || _items.isEmpty) return;

    double nextPull = _pullOffset + forwardDelta;

    if (!_isZoneDragging) {
      // Lossless reversal: crossing back to 0 unfreezes the inner scroll view.
      if (_pullDirection > 0 && nextPull <= 0.0) {
        _cancelPullToContent();
        return;
      }
      if (_pullDirection < 0 && nextPull >= 0.0) {
        _cancelPullToContent();
        return;
      }
    } else {
      if (nextPull > 0) {
        _pullDirection = 1;
      } else if (nextPull < 0) {
        _pullDirection = -1;
      }
    }

    final double extent = _viewportExtent();
    final double maxPull = extent * 0.95;
    nextPull = nextPull.clamp(-maxPull, maxPull);

    final bool isLastForward =
        nextPull > 0 && _pullStartPage >= _items.length - 1;
    final bool isFirstBackward = nextPull < 0 && _pullStartPage == 0;

    final double threshold =
        isFirstBackward ? extent * _closeFraction : extent * _commitFraction;
    if (!isLastForward) {
      final bool crossed = nextPull.abs() >= threshold;
      if (crossed && !_thresholdHapticFired) {
        _thresholdHapticFired = true;
        unawaited(HapticFeedback.lightImpact());
      } else if (!crossed && _thresholdHapticFired) {
        _thresholdHapticFired = false;
      }
    }

    double dismissY = 0.0;
    if (isFirstBackward) {
      dismissY = (-nextPull) * _closeDragFactor;
      _jumpOuterToPage(_pullStartPage, 0.0, extent);
    } else if (isLastForward) {
      _jumpOuterToPage(_pullStartPage, 0.0, extent);
    } else {
      _jumpOuterToPage(_pullStartPage, nextPull, extent);
    }

    setState(() {
      _pullOffset = nextPull;
      _dismissTranslateY = dismissY;
      if (isLastForward && nextPull >= 24.0) {
        _caughtUpVisible = true;
      }
    });
  }

  void _jumpOuterToPage(int pageIndex, double deltaPx, double extent) {
    if (!_pageController.hasClients || _items.length <= 1) return;
    final double maxScroll = (_items.length - 1) * extent;
    final double target = (pageIndex * extent + deltaPx).clamp(0.0, maxScroll);
    _pageController.position.jumpTo(target);
  }

  void _cancelPullToContent() {
    final double extent = _viewportExtent();
    _jumpOuterToPage(_pullStartPage, 0.0, extent);
    setState(() {
      _pullGate.isPulling = false;
      _pullDirection = 0;
      _pullOffset = 0.0;
      _dismissTranslateY = 0.0;
      _thresholdHapticFired = false;
      _isZoneDragging = false;
    });
  }

  void _endPull({required double vUp, required double vDown}) {
    if (!_pullGate.isPulling) return;
    final double extent = _viewportExtent();
    final double pull = _pullOffset;

    final bool canGoNext = _pullStartPage < _items.length - 1;
    final bool canGoPrev = _pullStartPage > 0;

    if (pull > 0) {
      if (canGoNext) {
        final bool commitByDistance = pull >= extent * _commitFraction;
        final bool commitByFlick =
            pull >= _commitMinPx && vUp >= _commitVelocityPxPerSec;
        if (commitByDistance || commitByFlick) {
          _isZoneDragging = false;
          unawaited(_goToPage(_pullStartPage + 1));
          return;
        }
      } else {
        // Last page: keep caught-up footer visible if user pulled meaningfully.
        final bool revealCaughtUp = pull >= 24.0;
        _springBack(keepCaughtUp: revealCaughtUp);
        return;
      }
    } else if (pull < 0) {
      final double pullDown = -pull;
      if (canGoPrev) {
        final bool commitByDistance = pullDown >= extent * _commitFraction;
        final bool commitByFlick =
            pullDown >= _commitMinPx && vDown >= _commitVelocityPxPerSec;
        if (commitByDistance || commitByFlick) {
          _isZoneDragging = false;
          unawaited(_goToPage(_pullStartPage - 1));
          return;
        }
      } else {
        final bool closeByDistance = pullDown >= extent * _closeFraction;
        final bool closeByFlick =
            pullDown >= _commitMinPx && vDown >= _closeVelocityPxPerSec;
        if (closeByDistance || closeByFlick) {
          _isZoneDragging = false;
          _pullGate.isPulling = false;
          _handleClose();
          return;
        }
      }
    }

    _springBack(keepCaughtUp: false);
  }

  void _springBack({required bool keepCaughtUp}) {
    final double extent = _viewportExtent();
    setState(() {
      _pullGate.isPulling = false;
      _pullDirection = 0;
      _pullOffset = 0.0;
      _dismissTranslateY = 0.0;
      _thresholdHapticFired = false;
      _isZoneDragging = false;
      if (keepCaughtUp) {
        _caughtUpVisible = true;
      }
    });

    if (_pageController.hasClients) {
      final double target = _pullStartPage * extent;
      if (_disableAnimations) {
        _pageController.position.jumpTo(target);
      } else {
        unawaited(
          _pageController.animateTo(
            target,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    }
  }

  bool _onPageScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical ||
        _isAnimatingPage) {
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      final bool atEnd = notification.metrics.extentAfter <= 4.0 &&
          (notification.metrics.pixels > 0.0 ||
              notification.metrics.maxScrollExtent <= 4.0);
      if (atEnd != _atBottomEdge) {
        setState(() => _atBottomEdge = atEnd);
      }
    } else if (notification is OverscrollNotification) {
      // Ignore passive momentum overscroll (dragDetails == null).
      if (notification.dragDetails == null ||
          _isKeyboardOrEditorActive(context)) {
        return false;
      }
      if (!_pullGate.isPulling) {
        if (notification.overscroll > 0) {
          _startPull(direction: 1, fromZone: false);
          _updatePullDelta(notification.overscroll);
        } else if (notification.overscroll < 0) {
          _startPull(direction: -1, fromZone: false);
          _updatePullDelta(notification.overscroll);
        }
      }
    }
    return false;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent ||
        _isAnimatingPage ||
        _items.length <= 1 ||
        _isKeyboardOrEditorActive(context)) {
      return;
    }
    final double dy = event.scrollDelta.dy;
    if (dy.abs() < 24.0) return;

    final ScrollController? controller = _pageScrollControllers[_currentIndex];
    if (controller == null || !controller.hasClients) return;
    final ScrollPosition pos = controller.position;

    final DateTime now = DateTime.now();
    if (_lastWheelPageSwitch != null &&
        now.difference(_lastWheelPageSwitch!) <
            const Duration(milliseconds: 420)) {
      return;
    }

    if (dy > 0 && pos.extentAfter <= 2.0) {
      _lastWheelPageSwitch = now;
      _handleRailNext();
    } else if (dy < 0 && pos.extentBefore <= 2.0 && _currentIndex > 0) {
      _lastWheelPageSwitch = now;
      _handleRailPrev();
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    _velocityTracker = VelocityTracker.withKind(event.kind);
    _velocityTracker?.addPosition(event.timeStamp, event.position);
  }

  void _onPointerMove(PointerMoveEvent event) {
    _velocityTracker?.addPosition(event.timeStamp, event.position);
    if (_pullGate.isPulling && !_isZoneDragging) {
      _updatePullDelta(-event.delta.dy);
    }
  }

  void _onPointerUpOrCancel() {
    if (_pullGate.isPulling && !_isZoneDragging) {
      final Velocity velocity =
          _velocityTracker?.getVelocity() ?? Velocity.zero;
      _endPull(
        vUp: -velocity.pixelsPerSecond.dy,
        vDown: velocity.pixelsPerSecond.dy,
      );
    }
    _velocityTracker = null;
  }

  void _onZoneDragStart(DragStartDetails _) {
    if (_isAnimatingPage || _items.isEmpty) return;
    _startPull(direction: 1, fromZone: true);
  }

  void _onZoneDragUpdate(DragUpdateDetails details) {
    if (!_isZoneDragging) return;
    _updatePullDelta(-details.delta.dy);
  }

  void _onZoneDragEnd(DragEndDetails details) {
    if (!_isZoneDragging) return;
    final double dyVel = details.velocity.pixelsPerSecond.dy;
    _endPull(vUp: -dyVel, vDown: dyVel);
  }

  void _onZoneDragCancel() {
    if (!_isZoneDragging) return;
    _springBack(keepCaughtUp: false);
  }

  // ---- HUD copy helpers ---------------------------------------------------

  String _formatChronoSuffix(HeroFeedItem item, int index, int total) {
    if (item is DjFeedItem) {
      return '#${item.dj.cityRank}';
    }
    if (item is ProducerFeedItem) {
      return '#${item.producer.cityRank}';
    }
    if (index == 0) return 'NEWEST';
    if (total > 1 && index == total - 1) return 'OLDEST';

    if (item is MemorialFeedItem) {
      final DateTime? parsed = item.chronoTimestamp;
      if (parsed != null) {
        return DateFormat('MMM d, yyyy').format(parsed.toUtc());
      }
      return item.memorial.dateLabel;
    }

    final DateTime? ts = item.chronoTimestamp;
    if (ts == null) return 'ARCHIVE';
    final Duration diff = DateTime.now().toUtc().difference(ts.toUtc());
    if (diff.isNegative || diff.inMinutes < 1) return 'JUST NOW';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d, yyyy').format(ts.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    if (widget.category == HeroPinCategory.livePins) {
      ref.listen<AsyncValue<Set<String>>>(
        blockedUserIdsProvider,
        (AsyncValue<Set<String>>? _, AsyncValue<Set<String>> next) {
          final Set<String>? blocked = next.valueOrNull;
          if (blocked != null && blocked.isNotEmpty) {
            _applyBlockedFilter(blocked);
          }
        },
      );
    }

    if (_items.isEmpty) {
      return const SizedBox.shrink();
    }

    final HeroFeedItem currentItem = _items[_currentIndex];
    final int total = _items.length;
    final Color accent = widget.category.accent;
    final bool keyboardOpen =
        (MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0) > 0;
    final double extent = _viewportExtent();

    return PopScope<ExactLocationFocus>(
      canPop: true,
      child: Focus(
        focusNode: _shortcutsFocusNode,
        autofocus: true,
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (_isEditingText()) return KeyEventResult.ignored;
          final LogicalKeyboardKey key = event.logicalKey;
          if (key == LogicalKeyboardKey.arrowDown ||
              key == LogicalKeyboardKey.pageDown ||
              key == LogicalKeyboardKey.keyJ) {
            _handleRailNext();
            return KeyEventResult.handled;
          }
          if (key == LogicalKeyboardKey.arrowUp ||
              key == LogicalKeyboardKey.pageUp ||
              key == LogicalKeyboardKey.keyK) {
            _handleRailPrev();
            return KeyEventResult.handled;
          }
          if (key == LogicalKeyboardKey.escape) {
            _handleClose();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Transform.translate(
          offset: Offset(0, _dismissTranslateY),
          child: Scaffold(
            key: const Key('vertical_pin_feed'),
            backgroundColor: AppTheme.bgDark,
            body: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.bgDark,
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 0.9,
                  colors: <Color>[
                    accent.withValues(alpha: 0.10),
                    AppTheme.bgDark,
                  ],
                ),
              ),
              child: Column(
                children: <Widget>[
                  // Zone A: Top HUD pill bar + progress bar
                  SafeArea(
                    bottom: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        GestureDetector(
                          key: const Key('feed_hud_drag_zone'),
                          behavior: HitTestBehavior.translucent,
                          onVerticalDragStart: _onZoneDragStart,
                          onVerticalDragUpdate: _onZoneDragUpdate,
                          onVerticalDragEnd: _onZoneDragEnd,
                          onVerticalDragCancel: _onZoneDragCancel,
                          child: _FeedHudBar(
                            category: widget.category,
                            currentIndex: _currentIndex,
                            total: total,
                            suffix: _formatChronoSuffix(
                              currentItem,
                              _currentIndex,
                              total,
                            ),
                            scopeLabel: widget.scopeLabel,
                            dotPulseAnimation: _dotPulseController,
                            disableAnimations: _disableAnimations,
                            onClose: _handleClose,
                            onTapPill: _handleHudPillTap,
                          ),
                        ),
                        _FeedProgressBar(
                          category: widget.category,
                          fraction: (_currentIndex + 1) / total,
                          disableAnimations: _disableAnimations,
                        ),
                      ],
                    ),
                  ),

                  // Center vertical swipe-up PageView + Rail + Hints + Cues
                  Expanded(
                    child: Stack(
                      children: <Widget>[
                        Listener(
                          behavior: HitTestBehavior.translucent,
                          onPointerDown: _onPointerDown,
                          onPointerMove: _onPointerMove,
                          onPointerUp: (_) => _onPointerUpOrCancel(),
                          onPointerCancel: (_) => _onPointerUpOrCancel(),
                          onPointerSignal: _onPointerSignal,
                          child: PageView.builder(
                            key: const Key('vertical_pin_feed_page_view'),
                            controller: _pageController,
                            scrollDirection: Axis.vertical,
                            physics: const NeverScrollableScrollPhysics(),
                            allowImplicitScrolling: false,
                            itemCount: total,
                            onPageChanged: (int newIndex) {
                              if (_pullGate.isPulling) return;
                              if (newIndex != _currentIndex) {
                                setState(() {
                                  _currentIndex = newIndex;
                                  _atBottomEdge = false;
                                  _caughtUpVisible = false;
                                });
                              }
                              _dismissSwipeHint();
                              _prefetchNextMedia();
                            },
                            itemBuilder: (BuildContext pageCtx, int index) {
                              final HeroFeedItem item = _items[index];
                              return _FeedItemPage(
                                key: ValueKey<String>(
                                  'vertical_pin_feed_page_state_${item.id}',
                                ),
                                wrapperKey: Key(
                                  'vertical_pin_feed_page_$index',
                                ),
                                item: item,
                                pullGate: _pullGate,
                                onScrollNotification: _onPageScrollNotification,
                                onRegisterController: (ScrollController c) =>
                                    _registerPageController(index, c),
                                onUnregisterController: (ScrollController c) =>
                                    _unregisterPageController(index, c),
                                onRequestRemoval: widget.onRequestRemoval,
                                onUpgradeToPro: widget.onUpgradeToPro,
                                onNavigateIncident: widget.onNavigateIncident,
                                onNavigateMemorial: widget.onNavigateMemorial,
                                onExploreArtistTree: widget.onExploreArtistTree,
                                onClaimLineage: widget.onClaimLineage,
                                onShareTop20Debate: widget.onShareTop20Debate,
                                onClaimCreatorSpot: widget.onClaimCreatorSpot,
                                onShareTop20DjDebate:
                                    widget.onShareTop20DjDebate,
                                onShowAllDjsOnMap: widget.onShowAllDjsOnMap,
                                onOpenRootsArtist: widget.onOpenRootsArtist,
                                onClaimProducerSpot: widget.onClaimProducerSpot,
                                onShareTop20ProducerDebate:
                                    widget.onShareTop20ProducerDebate,
                                onShowAllProducersOnMap:
                                    widget.onShowAllProducersOnMap,
                              );
                            },
                          ),
                        ),

                        // Floating right-edge TikTok Prev/Next/Comments/Share rail
                        Positioned(
                          right: 8,
                          bottom: 24,
                          child: _FeedRightRail(
                            category: widget.category,
                            currentIndex: _currentIndex,
                            total: total,
                            highlightNext: _showSwipeHint && _currentIndex == 0,
                            onPrev: _handleRailPrev,
                            onNext: _handleRailNext,
                            onComments: _handleRailComments,
                            onShare: _handleRailShare,
                          ),
                        ),

                        // Swipe hint on page 0 (n > 1)
                        if (_showSwipeHint &&
                            _currentIndex == 0 &&
                            total > 1 &&
                            _pullOffset == 0)
                          Positioned(
                            left: 16,
                            right: 64,
                            bottom: 14,
                            child: Center(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onVerticalDragStart: _onZoneDragStart,
                                onVerticalDragUpdate: _onZoneDragUpdate,
                                onVerticalDragEnd: _onZoneDragEnd,
                                onVerticalDragCancel: _onZoneDragCancel,
                                child: _SwipeHintPill(
                                  category: widget.category,
                                  total: total,
                                  bounceAnimation: _hintBounceController,
                                  disableAnimations: _disableAnimations,
                                  onTap: _handleRailNext,
                                ),
                              ),
                            ),
                          ),

                        // Bottom edge cue when inner scroll reaches end
                        if (!_showSwipeHint &&
                            _atBottomEdge &&
                            _pullOffset == 0 &&
                            !_caughtUpVisible)
                          Positioned(
                            left: 16,
                            right: 64,
                            bottom: 14,
                            child: Center(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onVerticalDragStart: _onZoneDragStart,
                                onVerticalDragUpdate: _onZoneDragUpdate,
                                onVerticalDragEnd: _onZoneDragEnd,
                                onVerticalDragCancel: _onZoneDragCancel,
                                child: _EdgeCuePill(
                                  category: widget.category,
                                  isLast: _currentIndex >= total - 1,
                                  onTap: _handleRailNext,
                                ),
                              ),
                            ),
                          ),

                        // Active pull progress capsule
                        if (_pullOffset != 0)
                          Positioned(
                            left: 16,
                            right: 64,
                            top: _pullOffset < 0 ? 12 : null,
                            bottom: _pullOffset > 0 ? 14 : null,
                            child: Center(
                              child: _PullIndicatorCapsule(
                                category: widget.category,
                                pullOffset: _pullOffset,
                                threshold: (_pullOffset < 0 &&
                                        _currentIndex == 0)
                                    ? extent * _closeFraction
                                    : extent * _commitFraction,
                                currentIndex: _currentIndex,
                                items: _items,
                              ),
                            ),
                          ),

                        // Last-page caught-up footer card
                        if (_caughtUpVisible && _currentIndex >= total - 1)
                          Positioned(
                            left: 14,
                            right: 62,
                            bottom: 12 +
                                (_pullOffset > 0
                                    ? _pullOffset * _lastPageRubberFactor * 0.25
                                    : 0),
                            child: _CaughtUpFooterCard(
                              category: widget.category,
                              total: total,
                              onBackToNewest: () {
                                unawaited(
                                  _goToPage(
                                    0,
                                    duration: const Duration(milliseconds: 450),
                                    curve: Curves.easeInOutCubic,
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Zone B: Sticky "Exact Location on Map" CTA bar
                  AnimatedSlide(
                    duration: _disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    offset: keyboardOpen ? const Offset(0, 1) : Offset.zero,
                    child: keyboardOpen
                        ? const SizedBox.shrink()
                        : GestureDetector(
                            key: const Key('feed_sticky_drag_zone'),
                            behavior: HitTestBehavior.translucent,
                            onVerticalDragStart: _onZoneDragStart,
                            onVerticalDragUpdate: _onZoneDragUpdate,
                            onVerticalDragEnd: _onZoneDragEnd,
                            onVerticalDragCancel: _onZoneDragCancel,
                            child: _StickyExactLocationBar(
                              category: widget.category,
                              onTapExactLocation: _handleExactLocationTap,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Scroll Physics & Per-Page Embedded Container
// =============================================================================

class _FeedHandoffScrollPhysics extends ScrollPhysics {
  const _FeedHandoffScrollPhysics({
    required this.gate,
    super.parent,
  });

  final _PullGate gate;

  @override
  _FeedHandoffScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _FeedHandoffScrollPhysics(
      gate: gate,
      parent: buildParent(ancestor),
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (gate.isPulling && position.axis == Axis.vertical) {
      return 0.0;
    }
    return super.applyPhysicsToUserOffset(position, offset);
  }
}

class _FeedPageScrollBehavior extends ScrollBehavior {
  const _FeedPageScrollBehavior(this.gate);

  final _PullGate gate;

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.unknown,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return _FeedHandoffScrollPhysics(
      gate: gate,
      parent: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
    );
  }
}

class _FeedItemPage extends StatefulWidget {
  const _FeedItemPage({
    super.key,
    required this.wrapperKey,
    required this.item,
    required this.pullGate,
    required this.onScrollNotification,
    required this.onRegisterController,
    required this.onUnregisterController,
    this.onRequestRemoval,
    this.onUpgradeToPro,
    this.onNavigateIncident,
    this.onNavigateMemorial,
    this.onExploreArtistTree,
    this.onClaimLineage,
    this.onShareTop20Debate,
    this.onClaimCreatorSpot,
    this.onShareTop20DjDebate,
    this.onShowAllDjsOnMap,
    this.onOpenRootsArtist,
    this.onClaimProducerSpot,
    this.onShareTop20ProducerDebate,
    this.onShowAllProducersOnMap,
  });

  final Key wrapperKey;
  final HeroFeedItem item;
  final _PullGate pullGate;
  final bool Function(ScrollNotification notification) onScrollNotification;
  final void Function(ScrollController controller) onRegisterController;
  final void Function(ScrollController controller) onUnregisterController;
  final void Function(Incident incident)? onRequestRemoval;
  final VoidCallback? onUpgradeToPro;
  final void Function(Incident incident)? onNavigateIncident;
  final void Function(HipHopMemorial memorial)? onNavigateMemorial;
  final void Function(RootsArtist artist)? onExploreArtistTree;
  final void Function(RootsArtist artist)? onClaimLineage;
  final FutureOr<void> Function(Top20DebateSharePayload payload)?
      onShareTop20Debate;
  final void Function(HipHopDj dj)? onClaimCreatorSpot;
  final FutureOr<void> Function(Top20DjDebateSharePayload payload)?
      onShareTop20DjDebate;
  final VoidCallback? onShowAllDjsOnMap;
  final void Function(String artistMbid)? onOpenRootsArtist;
  final void Function(HipHopProducer producer)? onClaimProducerSpot;
  final FutureOr<void> Function(Top20ProducerDebateSharePayload payload)?
      onShareTop20ProducerDebate;
  final VoidCallback? onShowAllProducersOnMap;

  @override
  State<_FeedItemPage> createState() => _FeedItemPageState();
}

class _FeedItemPageState extends State<_FeedItemPage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    widget.onRegisterController(_scrollController);
  }

  @override
  void dispose() {
    widget.onUnregisterController(_scrollController);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget embedded = switch (widget.item) {
      IncidentFeedItem(:final Incident incident) => _IncidentDetailCard(
          incident: incident,
          scrollController: _scrollController,
          onRequestRemoval: widget.onRequestRemoval,
          onUpgradeToPro: widget.onUpgradeToPro,
          onNavigate: widget.onNavigateIncident,
        ),
      MemorialFeedItem(:final HipHopMemorial memorial) => MemorialDetailSheet(
          memorial: memorial,
          scrollController: _scrollController,
          embeddedInFeed: true,
          onUpgradeToPro: widget.onUpgradeToPro,
          onNavigate: widget.onNavigateMemorial,
        ),
      TrackFeedItem(:final track, :final double lat, :final double lng) =>
        CreatorPinDetailSheet(
          track: track,
          lat: lat,
          lng: lng,
          scrollController: _scrollController,
          embeddedInFeed: true,
        ),
      LivePinFeedItem(:final LivePin pin) => LivePinDetailCard(
          pin: pin,
          scrollController: _scrollController,
          embeddedInFeed: true,
        ),
      LegendFeedItem(:final RootsArtist artist) => _LegendDetailCard(
          artist: artist,
          scrollController: _scrollController,
          onExploreArtistTree: widget.onExploreArtistTree,
          onClaimLineage: widget.onClaimLineage,
          onShareTop20Debate: widget.onShareTop20Debate,
        ),
      CultureSpotFeedItem(:final CultureSpot spot) => _CultureSpotDetailCard(
          spot: spot,
          scrollController: _scrollController,
        ),
      DjFeedItem(:final HipHopDj dj) => _DjDetailCard(
          dj: dj,
          scrollController: _scrollController,
          onClaimCreatorSpot: widget.onClaimCreatorSpot,
          onShareTop20DjDebate: widget.onShareTop20DjDebate,
          onShowAllDjsOnMap: widget.onShowAllDjsOnMap,
        ),
      ProducerFeedItem(:final HipHopProducer producer) => _ProducerDetailCard(
          producer: producer,
          scrollController: _scrollController,
          onOpenRootsArtist: widget.onOpenRootsArtist,
          onClaimCreatorSpot: widget.onClaimProducerSpot,
          onShareTop20ProducerDebate: widget.onShareTop20ProducerDebate,
          onShowAllProducersOnMap: widget.onShowAllProducersOnMap,
        ),
    };

    return Padding(
      key: widget.wrapperKey,
      padding: const EdgeInsets.only(top: 6),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: ColoredBox(
          color: AppTheme.surfaceDark,
          child: NotificationListener<ScrollNotification>(
            onNotification: widget.onScrollNotification,
            child: ScrollConfiguration(
              behavior: _FeedPageScrollBehavior(widget.pullGate),
              child: embedded,
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// HUD, Progress Bar, Right Rail, Sticky Bar, Hints & Cues
// =============================================================================

class _LegendDetailCard extends StatelessWidget {
  const _LegendDetailCard({
    required this.artist,
    required this.scrollController,
    this.onExploreArtistTree,
    this.onClaimLineage,
    this.onShareTop20Debate,
  });

  final RootsArtist artist;
  final ScrollController scrollController;
  final void Function(RootsArtist artist)? onExploreArtistTree;
  final void Function(RootsArtist artist)? onClaimLineage;
  final FutureOr<void> Function(Top20DebateSharePayload payload)?
      onShareTop20Debate;

  static const Color _rootsCyan = Color(0xFF06B6D4);
  static const Color _rootsGold = Color(0xFFF59E0B);
  static const Color _debateEmerald = Color(0xFF10B981);

  static String _resolveCitySlug(RootsArtist artist) {
    final explicit = (artist.originCitySlug ?? '').trim();
    if (explicit.isNotEmpty) return explicit.toLowerCase();
    return artist.originCity
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  Future<void> _handleDebateTop20Share(BuildContext context) async {
    final payload = buildTop20DebateSharePayload(
      citySlug: _resolveCitySlug(artist),
      cityName: artist.originCity,
      artistName: artist.name,
      cityRank: artist.cityRank,
      neighborhood: artist.neighborhood,
    );

    final callback = onShareTop20Debate;
    if (callback != null) {
      await callback(payload);
      return;
    }

    await _showTop20DebateShareSheet(context, payload);
  }

  Future<void> _copyDebatePayload(
    BuildContext context,
    Top20DebateSharePayload payload,
  ) async {
    await Clipboard.setData(ClipboardData(text: payload.message));
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Copied ${artist.originCity} Top 20 Debate invite to clipboard.',
          ),
        ),
      );
  }

  Future<void> _launchDebateLink(
    BuildContext context,
    Uri uri,
    Top20DebateSharePayload payload,
  ) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await _copyDebatePayload(context, payload);
      }
    } catch (_) {
      if (context.mounted) {
        await _copyDebatePayload(context, payload);
      }
    }
  }

  Future<void> _showTop20DebateShareSheet(
    BuildContext context,
    Top20DebateSharePayload payload,
  ) {
    final links = buildDebateMessengerLinks(payload);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            key: const ValueKey<String>('debate-top20-share-sheet'),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[_debateEmerald, _rootsGold],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppTheme.bgDark,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Debate ${artist.originCity} Top 20 Rappers',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'Share live 411 AppStore voting card to group chats & social feeds',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _debateEmerald.withValues(alpha: 0.45),
                    ),
                  ),
                  child: SelectableText(
                    payload.message,
                    key: const ValueKey<String>('debate-top20-share-message'),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[_debateEmerald, _rootsGold],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>('debate-share-copy-btn'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_copyDebatePayload(context, payload));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: AppTheme.bgDark,
                      minimumSize: const Size(double.infinity, 46),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text(
                      'Copy Debate Card & Link',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      key: const ValueKey<String>('debate-share-sms-btn'),
                      avatar: const Icon(Icons.sms_rounded, size: 16),
                      label: const Text('Text / SMS'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDebateLink(context, links.smsUri, payload),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>('debate-share-whatsapp-btn'),
                      avatar: const Icon(Icons.chat_rounded, size: 16),
                      label: const Text('WhatsApp'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDebateLink(
                            context,
                            links.whatsappUri,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>('debate-share-telegram-btn'),
                      avatar: const Icon(Icons.send_rounded, size: 16),
                      label: const Text('Telegram'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDebateLink(
                            context,
                            links.telegramUri,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>('debate-share-open-btn'),
                      avatar: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open Live Card'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDebateLink(context, links.cardUri, payload),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _initials(String name) {
    final parts = name
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'RL';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _handleExploreTree(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final callback = onExploreArtistTree;
    Navigator.of(context, rootNavigator: true).pop();
    if (callback != null) {
      callback(artist);
      return;
    }
    if (router != null) {
      unawaited(router.push('/roots/a/${artist.mbid}'));
    }
  }

  void _handleClaimLineage(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final callback = onClaimLineage;
    Navigator.of(context, rootNavigator: true).pop();
    if (callback != null) {
      callback(artist);
      return;
    }
    if (router != null) {
      final uri = Uri(
        path: '/creator',
        queryParameters: <String, String>{
          'mentorMbid': artist.mbid,
          'mentorName': artist.name,
          if (artist.originCity.trim().isNotEmpty)
            'city': artist.originCity.trim(),
          if ((artist.originStateCode ?? '').trim().isNotEmpty)
            'state': artist.originStateCode!.trim(),
        },
      );
      unawaited(router.push(uri.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedImageUrl =
        ArtistPortraitAvatar.resolveDisplayUrl(artist.imageUrl) ??
        ArtistPortraitAvatar.resolveDisplayUrl(
          ArtistPortraitAvatar.firstArtworkUrl(<Iterable<PreviewTrack>>[
            artist.topTracks,
          ]),
        );
    final hasNetworkImage =
        resolvedImageUrl != null && resolvedImageUrl.isNotEmpty;
    final mentors = artist.mentors.take(4).toList(growable: false);
    final followers = artist.followers.take(4).toList(growable: false);
    final peers = artist.peers.take(4).toList(growable: false);
    final hood = (artist.neighborhood ?? '').trim();
    final rankBadgeText = artist.cityRank != null
        ? '#${artist.cityRank} TOP 20 • HIPHOP FAMILY TREE'
        : 'TOP 20 RAPPER • HIPHOP FAMILY TREE';

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Emerald/gold HipHop Family Tree header banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF0A2434), Color(0xFF141C2B)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _rootsCyan.withValues(alpha: 0.55),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _rootsCyan.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _rootsCyan),
                        ),
                        child: Text(
                          rankBadgeText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF67E8F9),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _rootsGold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _rootsGold.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Text(
                        artist.eraLabel,
                        style: const TextStyle(
                          color: Color(0xFFFDE68A),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0xFF10B981), _rootsGold],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: _rootsGold.withValues(alpha: 0.35),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(2.4),
                      child: ClipOval(
                        child: hasNetworkImage
                            ? (kIsWeb
                                ? Image.network(
                                    resolvedImageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) =>
                                        _buildInitialsAvatar(),
                                  )
                                : CachedNetworkImage(
                                    imageUrl: resolvedImageUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) =>
                                        _buildInitialsAvatar(),
                                    errorWidget: (context, url, error) =>
                                        _buildInitialsAvatar(),
                                  ))
                            : _buildInitialsAvatar(),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            artist.cityRank != null
                                ? '#${artist.cityRank} ${artist.name}'
                                : artist.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hood.isNotEmpty
                                ? '$hood • ${artist.originDisplay}'
                                : artist.originDisplay,
                            style: const TextStyle(
                              color: Color(0xFF93C5FD),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (artist.primaryGenres.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: artist.primaryGenres
                                  .take(3)
                                  .map(
                                    (String g) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0E1726),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppTheme.borderSubtle,
                                        ),
                                      ),
                                      child: Text(
                                        g,
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (hasNetworkImage &&
                    ((artist.imageCredit ?? '').trim().isNotEmpty ||
                        (artist.imageLicense ?? '')
                            .trim()
                            .isNotEmpty)) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    <String>[
                      if ((artist.imageCredit ?? '').trim().isNotEmpty)
                        artist.imageCredit!.trim(),
                      if ((artist.imageLicense ?? '').trim().isNotEmpty)
                        artist.imageLicense!.trim(),
                    ].join(' • '),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Curated biography
          Text(
            artist.bioSummary,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13.5,
              height: 1.48,
            ),
          ),
          const SizedBox(height: 16),

          // Primary CTA: Explore Full Family Tree + Viral Debate Top 20 CTA
          Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[_rootsCyan, _rootsGold],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: ElevatedButton.icon(
                    key: Key('legend_feed_explore_tree_${artist.mbid}'),
                    onPressed: () => _handleExploreTree(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: AppTheme.bgDark,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    icon: const Icon(Icons.account_tree_rounded, size: 18),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Open HipHop Family Tree →',
                        maxLines: 1,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[_debateEmerald, _rootsGold],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>('debate-top20-share-btn'),
                    onPressed: () => unawaited(_handleDebateTop20Share(context)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: AppTheme.bgDark,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    icon: const Icon(
                      Icons.local_fire_department_rounded,
                      size: 18,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Debate Top 20',
                        maxLines: 1,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Secondary CTA: Claim Your Spot on Creator Portal
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: Key('legend_feed_claim_lineage_${artist.mbid}'),
              onPressed: () => _handleClaimLineage(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF67E8F9),
                backgroundColor: _rootsCyan.withValues(alpha: 0.08),
                side: BorderSide(color: _rootsCyan.withValues(alpha: 0.65)),
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.mic_external_on_rounded, size: 18),
              label: Text(
                '🎤 Inspired by ${artist.name}? Claim Your Spot →',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (mentors.isNotEmpty) ...<Widget>[
            _buildRelationSection(
              title: 'MENTORS & ROOTS (${artist.mentorTotal > mentors.length ? artist.mentorTotal : mentors.length})',
              neighbors: mentors,
              accent: _rootsGold,
              icon: Icons.south_rounded,
            ),
            const SizedBox(height: 12),
          ],
          if (followers.isNotEmpty) ...<Widget>[
            _buildRelationSection(
              title: 'FOLLOWERS & NEXT-GEN (${artist.followerTotal > followers.length ? artist.followerTotal : followers.length})',
              neighbors: followers,
              accent: _rootsCyan,
              icon: Icons.north_east_rounded,
            ),
            const SizedBox(height: 12),
          ],
          if (peers.isNotEmpty) ...<Widget>[
            _buildRelationSection(
              title: 'PEERS & COLLABORATORS',
              neighbors: peers,
              accent: AppTheme.accentEmerald,
              icon: Icons.sync_alt_rounded,
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1726),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: const Text(
              'Documented cultural & musical lineage for educational discovery. '
              'Influence connections do not imply endorsement or affiliation.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar() {
    return ColoredBox(
      color: const Color(0xFF0E1726),
      child: Center(
        child: Text(
          _initials(artist.name),
          style: const TextStyle(
            color: Color(0xFFFDE68A),
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildRelationSection({
    required String title,
    required List<EgoNeighbor> neighbors,
    required Color accent,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 14, color: accent),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: accent,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: neighbors.map((EgoNeighbor n) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent.withValues(alpha: 0.45)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    n.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    n.type.label,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(growable: false),
        ),
      ],
    );
  }
}

class _CultureSpotDetailCard extends StatelessWidget {
  const _CultureSpotDetailCard({
    required this.spot,
    required this.scrollController,
  });

  final CultureSpot spot;
  final ScrollController scrollController;

  static IconData _categoryIcon(CultureSpotCategory category) =>
      switch (category) {
        CultureSpotCategory.studio => Icons.mic_rounded,
        CultureSpotCategory.label => Icons.album_rounded,
        CultureSpotCategory.mediaRadioPodcast => Icons.podcasts_rounded,
        CultureSpotCategory.venueClub => Icons.nightlife_rounded,
        CultureSpotCategory.streetwear => Icons.checkroom_rounded,
      };

  Future<void> _openWebsite(BuildContext context, String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(spot.category.accentArgb);
    final website = (spot.websiteUrl ?? '').trim();
    final photoUrl = ArtistPortraitAvatar.resolveDisplayUrl(spot.imageUrl);

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  accent.withValues(alpha: 0.22),
                  const Color(0xFF121A29),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: accent.withValues(alpha: 0.60)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: accent),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(_categoryIcon(spot.category),
                              size: 13, color: accent),
                          const SizedBox(width: 5),
                          Text(
                            spot.category.displayLabel.toUpperCase(),
                            style: TextStyle(
                              color: accent,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (spot.foundedYear != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          'Est. ${spot.foundedYear}',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  spot.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  spot.locationSubtitle,
                  style: TextStyle(
                    color: accent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        spot.address,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (photoUrl != null && photoUrl.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 164,
                width: double.infinity,
                child: kIsWeb
                    ? Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      )
                    : CachedNetworkImage(
                        imageUrl: photoUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            spot.description,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13.5,
              height: 1.48,
            ),
          ),
          if (spot.notableArtists.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              'NOTABLE ARTISTS & CULTURE TIES',
              style: TextStyle(
                color: accent,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: spot.notableArtists.map((String artistName) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    artistName,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ],
          if (website.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: Key('culture_spot_website_${spot.id}'),
                onPressed: () => _openWebsite(context, website),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  backgroundColor: accent.withValues(alpha: 0.08),
                  side: BorderSide(color: accent.withValues(alpha: 0.65)),
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: const Text(
                  'Visit Official Website',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          // Move #5 — B2B Culture Spot Sponsorship / Claim CTA
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey<String>('claim-culture-spot-btn'),
              borderRadius: BorderRadius.circular(15),
              onTap: () => unawaited(
                showSpotSponsorshipSheet(context, spot: spot),
              ),
              child: Ink(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      const Color(0xFFF59E0B).withValues(alpha: 0.22),
                      const Color(0xFF1A160B),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.72),
                    width: 1.3,
                  ),
                ),
                child: const Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: Color(0x33F59E0B),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFFFDE68A),
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Own this Spot? Claim & Feature It →',
                            style: TextStyle(
                              color: Color(0xFFFDE68A),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'B2B featured glowing pin, city takeover banner & promo link.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11.5,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DjDetailCard extends StatelessWidget {
  const _DjDetailCard({
    required this.dj,
    required this.scrollController,
    this.onClaimCreatorSpot,
    this.onShareTop20DjDebate,
    this.onShowAllDjsOnMap,
  });

  final HipHopDj dj;
  final ScrollController scrollController;
  final void Function(HipHopDj dj)? onClaimCreatorSpot;
  final FutureOr<void> Function(Top20DjDebateSharePayload payload)?
      onShareTop20DjDebate;
  final VoidCallback? onShowAllDjsOnMap;

  static const Color _djViolet = Color(0xFF8B5CF6);
  static const Color _djCyan = Color(0xFF06B6D4);
  static const Color _djGold = Color(0xFFF59E0B);

  Future<void> _handleDebateTop20DjShare(BuildContext context) async {
    final payload = buildTop20DjDebateSharePayload(
      citySlug: dj.citySlug,
      cityName: dj.cityName,
      djName: dj.name,
      cityRank: dj.cityRank,
      neighborhood: dj.neighborhood,
    );

    final callback = onShareTop20DjDebate;
    if (callback != null) {
      await callback(payload);
      return;
    }

    await showTop20DjDebateShareSheet(context, dj: dj, payload: payload);
  }

  static Future<void> _copyDjDebatePayload(
    BuildContext context,
    HipHopDj dj,
    Top20DjDebateSharePayload payload,
  ) async {
    await Clipboard.setData(ClipboardData(text: payload.message));
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Copied ${dj.cityName} Top 20 DJs Debate invite to clipboard.',
          ),
        ),
      );
  }

  static Future<void> _launchDjDebateLink(
    BuildContext context,
    HipHopDj dj,
    Uri uri,
    Top20DjDebateSharePayload payload,
  ) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await _copyDjDebatePayload(context, dj, payload);
      }
    } catch (_) {
      if (context.mounted) {
        await _copyDjDebatePayload(context, dj, payload);
      }
    }
  }

  static Future<void> showTop20DjDebateShareSheet(
    BuildContext context, {
    required HipHopDj dj,
    required Top20DjDebateSharePayload payload,
  }) {
    final links = buildDjDebateMessengerLinks(payload);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            key: const ValueKey<String>('debate-top20-dj-share-sheet'),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[_djViolet, _djCyan],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.headphones_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Debate ${dj.cityName} Top 20 DJs',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'Share live 411 AppStore DJ ranking card to group chats & social feeds',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _djViolet.withValues(alpha: 0.50),
                    ),
                  ),
                  child: SelectableText(
                    payload.message,
                    key: const ValueKey<String>(
                      'debate-top20-dj-share-message',
                    ),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[_djViolet, _djCyan],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>('debate-dj-share-copy-btn'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_copyDjDebatePayload(context, dj, payload));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 46),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text(
                      'Copy Debate Card & Link',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      key: const ValueKey<String>('debate-dj-share-sms-btn'),
                      avatar: const Icon(Icons.sms_rounded, size: 16),
                      label: const Text('Text / SMS'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDjDebateLink(
                            context,
                            dj,
                            links.smsUri,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>(
                        'debate-dj-share-whatsapp-btn',
                      ),
                      avatar: const Icon(Icons.chat_rounded, size: 16),
                      label: const Text('WhatsApp'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDjDebateLink(
                            context,
                            dj,
                            links.whatsappUri,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>(
                        'debate-dj-share-telegram-btn',
                      ),
                      avatar: const Icon(Icons.send_rounded, size: 16),
                      label: const Text('Telegram'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDjDebateLink(
                            context,
                            dj,
                            links.telegramUri,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>('debate-dj-share-open-btn'),
                      avatar: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open Live Card'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchDjDebateLink(
                            context,
                            dj,
                            links.cardUri,
                            payload,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleClaimDjPin(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final callback = onClaimCreatorSpot;
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      nav.pop();
    }
    if (callback != null) {
      callback(dj);
      return;
    }
    if (router != null) {
      final uri = Uri(
        path: '/creator',
        queryParameters: <String, String>{
          if (dj.cityName.trim().isNotEmpty) 'city': dj.cityName.trim(),
          if (dj.stateCode.trim().isNotEmpty) 'state': dj.stateCode.trim(),
        },
      );
      unawaited(router.push(uri.toString()));
    }
  }

  void _handleShowAllDjsOnMap(BuildContext context) {
    final callback = onShowAllDjsOnMap;
    if (callback == null) return;
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      nav.pop();
    }
    callback();
  }

  @override
  Widget build(BuildContext context) {
    final specialtyColor = Color(dj.specialty.accentArgb);

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Electric violet/cyan Top 20 DJs header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF1A1033), Color(0xFF0E182A)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _djViolet.withValues(alpha: 0.65)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    // Violet/gold `#rank in City` badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[_djViolet, _djGold],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '#${dj.cityRank} in ${dj.cityName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    // Specialty pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: specialtyColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: specialtyColor.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Text(
                        dj.specialty.label,
                        style: TextStyle(
                          color: specialtyColor,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    // Era label pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _djCyan.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _djCyan.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Text(
                        dj.eraLabel,
                        style: const TextStyle(
                          color: Color(0xFF67E8F9),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: _djViolet.withValues(alpha: 0.48),
                            blurRadius: 14,
                          ),
                          BoxShadow(
                            color: _djCyan.withValues(alpha: 0.30),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: ArtistPortraitAvatar(
                        name: dj.name,
                        imageUrl: dj.imageUrl,
                        radius: 35,
                        borderColor: _djCyan,
                        borderWidth: 2.5,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '#${dj.cityRank} ${dj.name}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.place_rounded,
                                size: 14,
                                color: _djCyan,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  dj.locationSubtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF67E8F9),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x990B1020),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _djViolet.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'SIGNATURE CREDITS & KNOWN FOR',
                        style: TextStyle(
                          color: Color(0xFFC4B5FD),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        dj.knownFor,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Curated DJ biography
          Text(
            dj.bioSummary,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13.5,
              height: 1.48,
            ),
          ),
          const SizedBox(height: 16),

          // Primary CTA: Debate Top 20 DJs
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[_djViolet, _djCyan],
                ),
                borderRadius: BorderRadius.circular(13),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: _djViolet.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                key: const ValueKey<String>('debate-top20-dj-share-btn'),
                onPressed: () => unawaited(_handleDebateTop20DjShare(context)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.local_fire_department_rounded, size: 19),
                label: const Text(
                  'Debate Top 20 DJs',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Secondary CTA: DJ Creator Portal Glowing Pin Claim
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey<String>('claim-dj-pin-btn'),
              onPressed: () => _handleClaimDjPin(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFDE68A),
                backgroundColor: _djGold.withValues(alpha: 0.10),
                side: BorderSide(color: _djGold.withValues(alpha: 0.72)),
                minimumSize: const Size(double.infinity, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.headphones_rounded, size: 18),
              label: const Text(
                'DJ in This City? Claim Your Glowing Pin →',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.8),
              ),
            ),
          ),

          if (onShowAllDjsOnMap != null) ...<Widget>[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey<String>('show-all-20-djs-map-btn'),
                onPressed: () => _handleShowAllDjsOnMap(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF67E8F9),
                  backgroundColor: _djCyan.withValues(alpha: 0.08),
                  side: BorderSide(color: _djCyan.withValues(alpha: 0.55)),
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.map_rounded, size: 17),
                label: Text(
                  'Show All 20 ${dj.cityName} DJs on Map',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],

          if (dj.affiliations.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            const Text(
              'STATIONS, CREWS & RESIDENCIES',
              style: TextStyle(
                color: Color(0xFFC4B5FD),
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dj.affiliations.map((String affiliation) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _djViolet.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _djViolet.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    affiliation,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ],

          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1726),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: const Text(
              'Editorial Top 20 city DJ ranking curated for Hip-Hop culture '
              'discovery. Rankings do not imply endorsement or affiliation.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Crime-tab feed wrapper around [IncidentDetailSheet] surfacing a crisp
/// official **Agency / Source** badge (`allegedOffender.sourceAgency` or
/// `incident.sourceAgency`) and **`Live • 15m Sync`** freshness pill directly
/// above the incident & mugshot card while preserving the single scroll view,
/// Presumed Innocent banner, and 100% Free Record Removal flow.
class _IncidentDetailCard extends StatelessWidget {
  const _IncidentDetailCard({
    required this.incident,
    required this.scrollController,
    this.onRequestRemoval,
    this.onUpgradeToPro,
    this.onNavigate,
  });

  final Incident incident;
  final ScrollController scrollController;
  final void Function(Incident incident)? onRequestRemoval;
  final VoidCallback? onUpgradeToPro;
  final void Function(Incident incident)? onNavigate;

  @override
  Widget build(BuildContext context) {
    final offender = incident.allegedOffender;
    final String agencyLabel =
        (offender != null && offender.sourceAgency.trim().isNotEmpty)
            ? offender.sourceAgency.trim()
            : (incident.sourceAgency.trim().isNotEmpty
                ? incident.sourceAgency.trim()
                : 'Official Public Record');
    final bool hasMugshot = offender != null &&
        !offender.redacted &&
        (offender.bookingPhotoUrl ?? '').trim().isNotEmpty;

    return Column(
      children: <Widget>[
        Container(
          key: const ValueKey<String>('crime-card-agency-freshness-bar'),
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1524),
            border: Border(
              bottom: BorderSide(
                color: AppTheme.borderSubtle.withValues(alpha: 0.8),
              ),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              // Official Agency / Source pill
              Container(
                key: const ValueKey<String>('crime-card-agency-badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.50),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.verified_outlined,
                      size: 13,
                      color: AppTheme.accentCyan,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        agencyLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.accentCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Live • 15m Sync freshness badge
              Container(
                key: const ValueKey<String>('crime-card-live-sync-badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.accentEmerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentEmerald.withValues(alpha: 0.55),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.sync_rounded,
                      size: 12.5,
                      color: AppTheme.accentEmerald,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Live • 15m Sync',
                      style: TextStyle(
                        color: AppTheme.accentEmerald,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasMugshot)
                Container(
                  key: const ValueKey<String>('crime-card-mugshot-badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCrimson.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.accentCrimson.withValues(alpha: 0.55),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.badge_rounded,
                        size: 12.5,
                        color: Color(0xFFFCA5A5),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Mugshot Verified',
                        style: TextStyle(
                          color: Color(0xFFFCA5A5),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: IncidentDetailSheet(
            incident: incident,
            scrollController: scrollController,
            embeddedInFeed: true,
            onRequestRemoval: onRequestRemoval,
            onUpgradeToPro: onUpgradeToPro,
            onNavigate: onNavigate,
          ),
        ),
      ],
    );
  }
}

class _ProducerDetailCard extends StatelessWidget {
  const _ProducerDetailCard({
    required this.producer,
    required this.scrollController,
    this.onOpenRootsArtist,
    this.onClaimCreatorSpot,
    this.onShareTop20ProducerDebate,
    this.onShowAllProducersOnMap,
  });

  final HipHopProducer producer;
  final ScrollController scrollController;
  final void Function(String artistMbid)? onOpenRootsArtist;
  final void Function(HipHopProducer producer)? onClaimCreatorSpot;
  final FutureOr<void> Function(Top20ProducerDebateSharePayload payload)?
      onShareTop20ProducerDebate;
  final VoidCallback? onShowAllProducersOnMap;

  static const Color _prodAmber = Color(0xFFF59E0B);
  static const Color _prodOrange = Color(0xFFFB923C);
  static const Color _prodGoldLight = Color(0xFFFDE68A);
  static const Color _rootsCyan = Color(0xFF06B6D4);

  Future<void> _handleDebateTop20ProducerShare(BuildContext context) async {
    final payload = buildTop20ProducerDebateSharePayload(
      citySlug: producer.citySlug,
      cityName: producer.cityName,
      producerName: producer.name,
      cityRank: producer.cityRank,
      neighborhood: producer.neighborhood,
    );

    final callback = onShareTop20ProducerDebate;
    if (callback != null) {
      await callback(payload);
      return;
    }

    await showTop20ProducerDebateShareSheet(
      context,
      producer: producer,
      payload: payload,
    );
  }

  static Future<void> _copyProducerDebatePayload(
    BuildContext context,
    HipHopProducer producer,
    Top20ProducerDebateSharePayload payload,
  ) async {
    await Clipboard.setData(ClipboardData(text: payload.message));
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Copied ${producer.cityName} Top 20 Producers Debate invite to clipboard.',
          ),
        ),
      );
  }

  static Future<void> _launchProducerDebateLink(
    BuildContext context,
    HipHopProducer producer,
    String rawUrl,
    Top20ProducerDebateSharePayload payload,
  ) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      await _copyProducerDebatePayload(context, producer, payload);
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await _copyProducerDebatePayload(context, producer, payload);
      }
    } catch (_) {
      if (context.mounted) {
        await _copyProducerDebatePayload(context, producer, payload);
      }
    }
  }

  static Future<void> showTop20ProducerDebateShareSheet(
    BuildContext context, {
    required HipHopProducer producer,
    required Top20ProducerDebateSharePayload payload,
  }) {
    final links = buildProducerDebateMessengerLinks(payload);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            key: const ValueKey<String>('debate-top20-producer-share-sheet'),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[_prodAmber, _prodOrange],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.piano_rounded,
                        color: AppTheme.bgDark,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Debate ${producer.cityName} Top 20 Producers',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'Share live 411 AppStore producer ranking card to group chats & social feeds',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _prodAmber.withValues(alpha: 0.50),
                    ),
                  ),
                  child: SelectableText(
                    payload.message,
                    key: const ValueKey<String>(
                      'debate-top20-producer-share-message',
                    ),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[_prodAmber, _prodOrange],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>(
                      'debate-producer-share-copy-btn',
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(
                        _copyProducerDebatePayload(context, producer, payload),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: AppTheme.bgDark,
                      minimumSize: const Size(double.infinity, 46),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text(
                      'Copy Debate Card & Link',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      key: const ValueKey<String>(
                        'debate-producer-share-sms-btn',
                      ),
                      avatar: const Icon(Icons.sms_rounded, size: 16),
                      label: const Text('Text / SMS'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchProducerDebateLink(
                            context,
                            producer,
                            links.smsUrl,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>(
                        'debate-producer-share-whatsapp-btn',
                      ),
                      avatar: const Icon(Icons.chat_rounded, size: 16),
                      label: const Text('WhatsApp'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchProducerDebateLink(
                            context,
                            producer,
                            links.whatsappUrl,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>(
                        'debate-producer-share-telegram-btn',
                      ),
                      avatar: const Icon(Icons.send_rounded, size: 16),
                      label: const Text('Telegram'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchProducerDebateLink(
                            context,
                            producer,
                            links.telegramShareUrl,
                            payload,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>(
                        'debate-producer-share-open-btn',
                      ),
                      avatar: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open Live Card'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(
                          _launchProducerDebateLink(
                            context,
                            producer,
                            links.receiptUrl,
                            payload,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleOpenFamilyTree(BuildContext context) {
    if (producer.relatedArtistMbids.isEmpty) return;
    final primaryMbid = producer.relatedArtistMbids.first;
    final router = GoRouter.maybeOf(context);
    final callback = onOpenRootsArtist;
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      nav.pop();
    }
    if (callback != null) {
      callback(primaryMbid);
      return;
    }
    if (router != null) {
      unawaited(router.push('/roots/a/$primaryMbid'));
    }
  }

  void _handleClaimProducerPin(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final callback = onClaimCreatorSpot;
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      nav.pop();
    }
    if (callback != null) {
      callback(producer);
      return;
    }
    if (router != null) {
      final uri = Uri(
        path: '/creator',
        queryParameters: <String, String>{
          if (producer.cityName.trim().isNotEmpty)
            'city': producer.cityName.trim(),
          if (producer.stateCode.trim().isNotEmpty)
            'state': producer.stateCode.trim(),
        },
      );
      unawaited(router.push(uri.toString()));
    }
  }

  void _handleShowAllProducersOnMap(BuildContext context) {
    final callback = onShowAllProducersOnMap;
    if (callback == null) return;
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      nav.pop();
    }
    callback();
  }

  @override
  Widget build(BuildContext context) {
    final specialtyColor = Color(producer.specialty.accentArgb);

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Warm gold/amber studio Top 20 Producers header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF2B1C09), Color(0xFF141824)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _prodAmber.withValues(alpha: 0.65)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    // Gold/amber `#rank in City` badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[_prodAmber, _prodOrange],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '#${producer.cityRank} in ${producer.cityName}',
                        style: const TextStyle(
                          color: AppTheme.bgDark,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    // Specialty pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: specialtyColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: specialtyColor.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Text(
                        producer.specialty.label,
                        style: TextStyle(
                          color: specialtyColor,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    // Era label pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _prodGoldLight.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _prodGoldLight.withValues(alpha: 0.48),
                        ),
                      ),
                      child: Text(
                        producer.eraLabel,
                        style: const TextStyle(
                          color: _prodGoldLight,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: _prodAmber.withValues(alpha: 0.50),
                            blurRadius: 14,
                          ),
                          BoxShadow(
                            color: _prodOrange.withValues(alpha: 0.30),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: ArtistPortraitAvatar(
                        name: producer.name,
                        imageUrl: producer.imageUrl,
                        radius: 35,
                        borderColor: _prodAmber,
                        borderWidth: 2.5,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '#${producer.cityRank} ${producer.name}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.place_rounded,
                                size: 14,
                                color: _prodAmber,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  producer.locationSubtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _prodGoldLight,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (producer.signatureTracks.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x990B1020),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _prodAmber.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'SIGNATURE BEATS / HITS',
                          style: TextStyle(
                            color: _prodGoldLight,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: producer.signatureTracks.map((String hit) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _prodAmber.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _prodAmber.withValues(alpha: 0.50),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.graphic_eq_rounded,
                                    size: 12,
                                    color: _prodAmber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    hit,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(growable: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Curated Producer biography
          Text(
            producer.bioSummary,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13.5,
              height: 1.48,
            ),
          ),
          const SizedBox(height: 16),

          // Primary CTA 1: Explore HipHop Family Tree →
          if (producer.relatedArtistMbids.isNotEmpty) ...<Widget>[
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[_rootsCyan, _prodAmber],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: ElevatedButton.icon(
                  key: const ValueKey<String>('producer-family-tree-btn'),
                  onPressed: () => _handleOpenFamilyTree(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: AppTheme.bgDark,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: const Icon(Icons.account_tree_rounded, size: 19),
                  label: const Text(
                    'Explore HipHop Family Tree →',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Primary CTA 2: Debate Top 20 Producers
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[_prodAmber, _prodOrange],
                ),
                borderRadius: BorderRadius.circular(13),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: _prodAmber.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                key: const ValueKey<String>('debate-top20-producer-share-btn'),
                onPressed: () =>
                    unawaited(_handleDebateTop20ProducerShare(context)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: AppTheme.bgDark,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.local_fire_department_rounded, size: 19),
                label: const Text(
                  'Debate Top 20 Producers',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Secondary CTA: Producer Creator Portal Glowing Pin Claim
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey<String>('claim-producer-pin-btn'),
              onPressed: () => _handleClaimProducerPin(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: _prodGoldLight,
                backgroundColor: _prodAmber.withValues(alpha: 0.10),
                side: BorderSide(color: _prodAmber.withValues(alpha: 0.72)),
                minimumSize: const Size(double.infinity, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.piano_rounded, size: 18),
              label: const Text(
                'Producer in This City? Claim Your Glowing Pin →',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.6),
              ),
            ),
          ),

          if (onShowAllProducersOnMap != null) ...<Widget>[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey<String>('show-all-20-producers-map-btn'),
                onPressed: () => _handleShowAllProducersOnMap(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF67E8F9),
                  backgroundColor: _rootsCyan.withValues(alpha: 0.08),
                  side: BorderSide(color: _rootsCyan.withValues(alpha: 0.55)),
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.map_rounded, size: 17),
                label: Text(
                  'Show All 20 ${producer.cityName} Producers on Map',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],

          if (producer.affiliations.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            const Text(
              'LABELS, STUDIOS & COLLECTIVES',
              style: TextStyle(
                color: _prodGoldLight,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: producer.affiliations.map((String affiliation) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _prodAmber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _prodAmber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    affiliation,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ],

          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1726),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: const Text(
              'Editorial Top 20 city producer ranking curated for Hip-Hop '
              'culture discovery. Rankings do not imply endorsement or '
              'affiliation.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedHudBar extends StatelessWidget {
  const _FeedHudBar({
    required this.category,
    required this.currentIndex,
    required this.total,
    required this.suffix,
    required this.dotPulseAnimation,
    required this.disableAnimations,
    required this.onClose,
    required this.onTapPill,
    this.scopeLabel,
  });

  final HeroPinCategory category;
  final int currentIndex;
  final int total;
  final String suffix;
  final String? scopeLabel;
  final Animation<double> dotPulseAnimation;
  final bool disableAnimations;
  final VoidCallback onClose;
  final VoidCallback onTapPill;

  @override
  Widget build(BuildContext context) {
    final Color accent = category.accent;
    final Color secondary = category.secondary;
    final bool useGradientBorder = category == HeroPinCategory.indieStream ||
        category == HeroPinCategory.livePins ||
        category == HeroPinCategory.cityLegends ||
        category == HeroPinCategory.cultureSpots ||
        category == HeroPinCategory.topDjs ||
        category == HeroPinCategory.topProducers;
    final String trimmedScope = (scopeLabel ?? '').trim();

    Widget buildCenterPillContent() {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (disableAnimations)
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
            )
          else
            FadeTransition(
              opacity: Tween<double>(begin: 0.4, end: 1.0)
                  .animate(dotPulseAnimation),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.7),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 7),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(
                      text: category.displayTitle,
                      style: TextStyle(
                        color: accent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    TextSpan(
                      text: ' • ${currentIndex + 1} of $total • $suffix',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
              ),
            ),
          ),
        ],
      );
    }

    final Widget pill = GestureDetector(
      key: const Key('feed_hud_counter'),
      onTap: onTapPill,
      child: useGradientBorder
          ? Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[accent, secondary],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xC70B0F17),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: buildCenterPillContent(),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xC70B0F17),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent),
              ),
              child: buildCenterPillContent(),
            ),
    );

    return SizedBox(
      key: const Key('feed_hud'),
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: <Widget>[
            Semantics(
              button: true,
              label: 'Close feed',
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Material(
                    color: const Color(0xB80B0F17),
                    shape: const CircleBorder(
                      side: BorderSide(color: AppTheme.borderSubtle),
                    ),
                    child: InkWell(
                      key: const Key('feed_close_button'),
                      customBorder: const CircleBorder(),
                      onTap: onClose,
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Center(child: pill),
            ),
            if (trimmedScope.isNotEmpty) ...<Widget>[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xB80B0F17),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Text(
                  trimmedScope.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ] else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

class _FeedProgressBar extends StatelessWidget {
  const _FeedProgressBar({
    required this.category,
    required this.fraction,
    required this.disableAnimations,
  });

  final HeroPinCategory category;
  final double fraction;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    final double clamped = fraction.clamp(0.0, 1.0);
    return Container(
      key: const Key('feed_progress'),
      height: 2,
      width: double.infinity,
      color: AppTheme.borderSubtle,
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return AnimatedContainer(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: constraints.maxWidth * clamped,
            height: 2,
            decoration: BoxDecoration(gradient: category.ctaGradient),
          );
        },
      ),
    );
  }
}

class _FeedRightRail extends StatelessWidget {
  const _FeedRightRail({
    required this.category,
    required this.currentIndex,
    required this.total,
    required this.highlightNext,
    required this.onPrev,
    required this.onNext,
    required this.onComments,
    required this.onShare,
  });

  final HeroPinCategory category;
  final int currentIndex;
  final int total;
  final bool highlightNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onComments;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final bool hasPrev = currentIndex > 0;
    final bool hasNext = currentIndex < total - 1;
    final Color accent = category.accent;

    return Column(
      key: const Key('feed_rail'),
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _RailChipButton(
          buttonKey: const Key('feed_rail_prev'),
          icon: Icons.keyboard_arrow_up_rounded,
          semanticsLabel: hasPrev
              ? 'Previous item, $currentIndex of $total'
              : 'At newest item',
          enabled: hasPrev,
          onTap: hasPrev ? onPrev : null,
        ),
        const SizedBox(height: 10),
        _RailChipButton(
          buttonKey: const Key('feed_rail_next'),
          icon: Icons.keyboard_arrow_down_rounded,
          semanticsLabel: hasNext
              ? 'Next item, ${currentIndex + 2} of $total'
              : 'All caught up, $total of $total',
          enabled: true,
          highlighted: highlightNext && hasNext,
          highlightColor: accent,
          highlightForeground: category.ctaForeground,
          onTap: onNext,
        ),
        const SizedBox(height: 10),
        _RailChipButton(
          buttonKey: const Key('feed_rail_comments'),
          icon: Icons.mode_comment_outlined,
          semanticsLabel: 'Jump to comments',
          enabled: true,
          onTap: onComments,
        ),
        const SizedBox(height: 10),
        _RailChipButton(
          buttonKey: const Key('feed_rail_share'),
          icon: Icons.sensors_rounded,
          semanticsLabel: 'Share Live Pin',
          enabled: true,
          onTap: onShare,
        ),
      ],
    );
  }
}

class _RailChipButton extends StatelessWidget {
  const _RailChipButton({
    required this.buttonKey,
    required this.icon,
    required this.semanticsLabel,
    required this.enabled,
    required this.onTap,
    this.highlighted = false,
    this.highlightColor,
    this.highlightForeground,
  });

  final Key buttonKey;
  final IconData icon;
  final String semanticsLabel;
  final bool enabled;
  final VoidCallback? onTap;
  final bool highlighted;
  final Color? highlightColor;
  final Color? highlightForeground;

  @override
  Widget build(BuildContext context) {
    final Color bg = highlighted
        ? (highlightColor ?? AppTheme.accentCrimson)
        : const Color(0xB80B0F17);
    final Color fg = highlighted
        ? (highlightForeground ?? Colors.white)
        : AppTheme.textPrimary;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.35,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: highlighted
                  ? (highlightColor ?? AppTheme.accentCrimson)
                  : AppTheme.borderSubtle,
            ),
            boxShadow: highlighted && highlightColor != null
                ? <BoxShadow>[
                    BoxShadow(
                      color: highlightColor!.withValues(alpha: 0.45),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: buttonKey,
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: Icon(icon, size: 22, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _StickyExactLocationBar extends StatelessWidget {
  const _StickyExactLocationBar({
    required this.category,
    required this.onTapExactLocation,
  });

  final HeroPinCategory category;
  final VoidCallback onTapExactLocation;

  @override
  Widget build(BuildContext context) {
    final Color accent = category.accent;
    final Color fg = category.ctaForeground;

    return Container(
      key: const Key('feed_sticky_bar'),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border(
          top: BorderSide(color: AppTheme.borderSubtle),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: category.ctaGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('feed_exact_location_button'),
                  borderRadius: BorderRadius.circular(24),
                  onTap: onTapExactLocation,
                  child: SizedBox(
                    height: 48,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.my_location_rounded,
                            size: 20,
                            color: fg,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Exact Location on Map',
                                maxLines: 1,
                                style: TextStyle(
                                  color: fg,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeHintPill extends StatelessWidget {
  const _SwipeHintPill({
    required this.category,
    required this.total,
    required this.bounceAnimation,
    required this.disableAnimations,
    required this.onTap,
  });

  final HeroPinCategory category;
  final int total;
  final Animation<double> bounceAnimation;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accent = category.accent;
    return GestureDetector(
      key: const Key('feed_swipe_hint'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xD90B0F17),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedBuilder(
              animation: bounceAnimation,
              builder: (BuildContext context, Widget? child) {
                final double dy =
                    disableAnimations ? 0.0 : -6.0 * bounceAnimation.value;
                return Transform.translate(
                  offset: Offset(0, dy),
                  child: child,
                );
              },
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 18,
                color: accent,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Swipe up for #2 of $total',
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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

class _EdgeCuePill extends StatelessWidget {
  const _EdgeCuePill({
    required this.category,
    required this.isLast,
    required this.onTap,
  });

  final HeroPinCategory category;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accent = category.accent;
    return GestureDetector(
      key: const Key('feed_edge_cue'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xD90B0F17),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.5)),
        ),
        child: Text(
          isLast ? "You're all caught up" : '˄ Swipe up for next',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PullIndicatorCapsule extends StatelessWidget {
  const _PullIndicatorCapsule({
    required this.category,
    required this.pullOffset,
    required this.threshold,
    required this.currentIndex,
    required this.items,
  });

  final HeroPinCategory category;
  final double pullOffset;
  final double threshold;
  final int currentIndex;
  final List<HeroFeedItem> items;

  @override
  Widget build(BuildContext context) {
    final Color accent = category.accent;
    final double progress =
        threshold > 0 ? (pullOffset.abs() / threshold).clamp(0.0, 1.0) : 0.0;
    final bool ready = progress >= 1.0;

    final String label;
    if (pullOffset > 0) {
      if (currentIndex < items.length - 1) {
        final next = items[currentIndex + 1];
        label = '˄ Release for #${currentIndex + 2} • ${next.title}';
      } else {
        label = "You're all caught up";
      }
    } else {
      if (currentIndex > 0) {
        final prev = items[currentIndex - 1];
        label = '˅ Release for #$currentIndex • ${prev.title}';
      } else {
        label = '˅ Release to close';
      }
    }

    return Container(
      key: const Key('feed_pull_indicator'),
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xEB0E1624),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ready ? accent : accent.withValues(alpha: 0.5),
          width: ready ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 16,
            height: 16,
            child: ready
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 11,
                      color: category.ctaForeground,
                    ),
                  )
                : CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2,
                    color: accent,
                    backgroundColor: AppTheme.borderSubtle,
                  ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaughtUpFooterCard extends StatelessWidget {
  const _CaughtUpFooterCard({
    required this.category,
    required this.total,
    required this.onBackToNewest,
  });

  final HeroPinCategory category;
  final int total;
  final VoidCallback onBackToNewest;

  @override
  Widget build(BuildContext context) {
    final Color accent = category.accent;
    return Container(
      key: const Key('feed_end_caught_up'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xEB0E1624),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.check_circle_outline_rounded, color: accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "You're all caught up • $total of $total • OLDEST",
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            key: const Key('feed_back_to_newest'),
            onPressed: onBackToNewest,
            style: TextButton.styleFrom(
              foregroundColor: accent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Back to Newest',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
