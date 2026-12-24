import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/config/compliance_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../../geo_radio/domain/track_model.dart';
import '../../geo_radio/presentation/geo_radio_controller.dart';
import '../../monetization/presentation/artist_boost_sheet.dart';
import '../../roots_streams/data/curated_roots_catalog.dart';
import '../../roots_streams/domain/roots_models.dart';
import '../data/creator_upload_repository.dart';
import '../domain/track_upload_request.dart';
import 'audio_file_picker_helper.dart';
import 'creator_portal_controller.dart';

/// Indie Creator Portal Screen.
/// Allows independent musicians and podcast hosts to upload hyper-local audio,
/// certify 100% ownership under strict legal warranties, and boost streams to
/// specific cities or ZIP codes on Indie Stream/Podcast.
class CreatorPortalScreen extends ConsumerStatefulWidget {
  final void Function(IndieTrack track)? onTrackPublished;
  final void Function(String trackId, String targetZip, DateTime boostedUntil)?
      onTrackBoosted;
  final Future<PlatformFile?> Function()? pickAudioOverride;
  final Future<PlatformFile?> Function()? pickCoverOverride;
  final String? initialMentorMbid;
  final String? initialMentorName;
  final String? initialCity;
  final String? initialState;

  const CreatorPortalScreen({
    super.key,
    this.onTrackPublished,
    this.onTrackBoosted,
    this.pickAudioOverride,
    this.pickCoverOverride,
    this.initialMentorMbid,
    this.initialMentorName,
    this.initialCity,
    this.initialState,
  });

  @override
  ConsumerState<CreatorPortalScreen> createState() =>
      _CreatorPortalScreenState();
}

class _CreatorPortalScreenState extends ConsumerState<CreatorPortalScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _artistController = TextEditingController();
  final TextEditingController _cityController =
      TextEditingController(text: 'Atlanta');
  final TextEditingController _stateController =
      TextEditingController(text: 'GA');
  final TextEditingController _zipController =
      TextEditingController(text: '30308');
  final TextEditingController _signatureController = TextEditingController();
  final TextEditingController _mentorSearchController = TextEditingController();
  final TextEditingController _djResidencyController = TextEditingController();
  final TextEditingController _producerCreditsController =
      TextEditingController();
  final List<({String mbid, String name, String origin})> _selectedMentors =
      <({String mbid, String name, String origin})>[];

  String _selectedGenre = 'Southern Hip-Hop';
  static const List<String> _djGenres = <String>[
    'DJ Mix / Club Set',
    'DJ Radio Drop',
    'Chopped & Screwed Set',
  ];
  static const List<String> _producerGenres = <String>[
    'Beat / Instrumental',
    'Producer Tag / Loop Pack',
    'Studio Session',
  ];
  static const List<String> _musicGenres = <String>[
    'Southern Hip-Hop',
    'Alt R&B',
    'Trap Soul',
    'Indie Rock',
    'Electronic',
    'Afrobeats',
    'Jazz / Instrumental',
    'Boom Bap',
    'Pop',
  ];
  static const List<String> _podcastGenres = <String>[
    'Podcast / True Crime',
    'Podcast / Culture & News',
    'Podcast / Talk & Comedy',
    'Spoken Word / Interview',
  ];
  static const List<String> _genres = <String>[
    ..._musicGenres,
    ..._djGenres,
    ..._producerGenres,
    ..._podcastGenres,
  ];

  String? _selectedAudioFileName;
  String? _selectedAudioMimeType;
  int _selectedAudioSizeBytes = 0;
  String? _localAudioPath;
  Uint8List? _selectedAudioBytes;

  String? _selectedCoverFileName;
  String? _selectedCoverMimeType;
  String? _localCoverPath;
  Uint8List? _selectedCoverBytes;

  bool _owns100Percent = false;
  bool _useGenericCoverArt = false;
  bool _certifiesCleanArtwork = false;
  bool _isPickingAudio = false;
  bool _isPickingCover = false;
  bool _isScreeningCover = false;
  String? _coverRejectionNotice;

  @override
  void initState() {
    super.initState();
    final initCity = widget.initialCity?.trim();
    if (initCity != null && initCity.isNotEmpty) {
      _cityController.text = initCity;
    }
    final initState = widget.initialState?.trim();
    if (initState != null && initState.isNotEmpty) {
      _stateController.text = initState.toUpperCase();
    }
    final initMentorMbid = widget.initialMentorMbid?.trim().toLowerCase();
    if (initMentorMbid != null && initMentorMbid.isNotEmpty) {
      final catalogArtist = CuratedRootsCatalog.artistsByMbid[initMentorMbid];
      if (catalogArtist != null) {
        _selectedMentors.add((
          mbid: catalogArtist.mbid,
          name: catalogArtist.name,
          origin: catalogArtist.originDisplay,
        ));
      } else {
        final fallbackName = widget.initialMentorName?.trim();
        _selectedMentors.add((
          mbid: initMentorMbid,
          name: (fallbackName != null && fallbackName.isNotEmpty)
              ? fallbackName
              : initMentorMbid,
          origin: '',
        ));
      }
    }
    _signatureController.addListener(_onFormFieldChanged);
    _titleController.addListener(_onFormFieldChanged);
    _artistController.addListener(_onFormFieldChanged);
    _mentorSearchController.addListener(_onFormFieldChanged);
  }

  void _onFormFieldChanged() {
    if (mounted) setState(() {});
  }

  void _addMentor(RootsArtist artist) {
    if (_selectedMentors.length >= CreatorUploadRepositoryImpl.maxInfluenceMbids) {
      return;
    }
    if (_selectedMentors.any((m) => m.mbid == artist.mbid)) {
      return;
    }
    setState(() {
      _selectedMentors.add((
        mbid: artist.mbid,
        name: artist.name,
        origin: artist.originDisplay,
      ));
      _mentorSearchController.clear();
    });
  }

  void _removeMentor(String mbid) {
    setState(() {
      _selectedMentors.removeWhere((m) => m.mbid == mbid);
    });
  }

  List<RootsArtist> _mentorSuggestions() {
    final query = _mentorSearchController.text.trim().toLowerCase();
    final selectedIds = _selectedMentors.map((m) => m.mbid).toSet();
    final cityQuery = _cityController.text.trim().toLowerCase();
    final candidates = CuratedRootsCatalog.artists.where((RootsArtist a) {
      if (selectedIds.contains(a.mbid)) return false;
      if (query.isEmpty) return a.isHipHopLegend;
      return a.name.toLowerCase().contains(query) ||
          a.originCity.toLowerCase().contains(query) ||
          (a.originStateCode ?? '').toLowerCase().contains(query) ||
          a.primaryGenres.any((String g) => g.toLowerCase().contains(query));
    }).toList(growable: false);

    if (query.isEmpty && cityQuery.isNotEmpty) {
      final sorted = List<RootsArtist>.from(candidates)
        ..sort((RootsArtist a, RootsArtist b) {
          final aLocal = a.originCity.toLowerCase() == cityQuery ? 0 : 1;
          final bLocal = b.originCity.toLowerCase() == cityQuery ? 0 : 1;
          if (aLocal != bLocal) return aLocal.compareTo(bLocal);
          return a.name.compareTo(b.name);
        });
      return sorted.take(6).toList(growable: false);
    }
    return candidates.take(6).toList(growable: false);
  }

  @override
  void dispose() {
    _signatureController.removeListener(_onFormFieldChanged);
    _titleController.removeListener(_onFormFieldChanged);
    _artistController.removeListener(_onFormFieldChanged);
    _mentorSearchController.removeListener(_onFormFieldChanged);
    _titleController.dispose();
    _artistController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _signatureController.dispose();
    _mentorSearchController.dispose();
    _djResidencyController.dispose();
    _producerCreditsController.dispose();
    super.dispose();
  }

  bool get _isDjGenre => _djGenres.contains(_selectedGenre);

  bool get _isProducerGenre => _producerGenres.contains(_selectedGenre);

  bool get _isPodcastSelected => isPodcastGenre(_selectedGenre);

  static String _composeUploadTitle(String rawTitle, String rawCredits) {
    final String baseTitle = rawTitle.trim();
    final String credits = rawCredits.trim();
    if (credits.isEmpty) {
      return baseTitle.length <= 200 ? baseTitle : baseTitle.substring(0, 200);
    }
    const String separator = ' • ';
    if (baseTitle.length + separator.length + credits.length <= 200) {
      return '$baseTitle$separator$credits';
    }
    final int remaining = 200 - baseTitle.length - separator.length;
    if (remaining <= 3) {
      return baseTitle.length <= 200 ? baseTitle : baseTitle.substring(0, 200);
    }
    return '$baseTitle$separator${credits.substring(0, remaining - 3)}...';
  }

  bool get _isWarrantyValid =>
      _owns100Percent && _signatureController.text.trim().length >= 2;

  bool get _hasCustomCover =>
      !_useGenericCoverArt && _selectedCoverFileName != null;

  bool get _isCoverSafetyValid => !_hasCustomCover || _certifiesCleanArtwork;

  bool get _canUpload =>
      _isWarrantyValid &&
      _isCoverSafetyValid &&
      !_isScreeningCover &&
      _selectedAudioFileName != null &&
      _titleController.text.trim().isNotEmpty &&
      _artistController.text.trim().isNotEmpty;

  Future<PlatformFile?> _invokePlatformAudioPicker() async {
    if (widget.pickAudioOverride != null) {
      return widget.pickAudioOverride!();
    }

    final AudioPickerRequestConfig config = resolveAudioPickerConfig(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
    );

    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: config.type,
        allowedExtensions: config.allowedExtensions,
        withData: config.withData,
        withReadStream: config.withReadStream,
      );
    } on PlatformException {
      // Fallback for mobile devices whose document provider rejects `audio/*`
      // filtering (or hides `.m4a` files under generic MIME types).
      final bool isMobile = !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);
      if (!isMobile) rethrow;
      result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: false,
        withReadStream: true,
      );
    }

    if (result == null || result.files.isEmpty) {
      return null;
    }
    return result.files.first;
  }

  Future<void> _pickAudioFile() async {
    setState(() => _isPickingAudio = true);
    try {
      final PlatformFile? file = await _invokePlatformAudioPicker();
      if (file == null) return;

      final ValidatedPickedAudio validated = await validateAndReadPickedAudio(
        file,
        isWeb: kIsWeb,
      );

      if (mounted) {
        setState(() {
          _selectedAudioFileName = validated.fileName;
          _selectedAudioMimeType = validated.normalizedMimeType;
          _selectedAudioSizeBytes = validated.sizeBytes;
          _localAudioPath = validated.localPath;
          _selectedAudioBytes = validated.bytes;
        });
      }
    } on AudioPickValidationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentCrimson,
            content: Text(e.message),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentCrimson,
            content: Text('Audio pick error: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingAudio = false);
      }
    }
  }

  Future<PlatformFile?> _invokePlatformCoverPicker() async {
    if (widget.pickCoverOverride != null) {
      return widget.pickCoverOverride!();
    }
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      return null;
    }
    return result.files.first;
  }

  Future<void> _pickCoverArt() async {
    setState(() {
      _isPickingCover = true;
      _coverRejectionNotice = null;
    });
    try {
      final PlatformFile? file = await _invokePlatformCoverPicker();
      if (file == null) return;

      final coverFmt =
          CreatorUploadRepositoryImpl.normalizeCoverFormat(null, file.name);
      if (coverFmt == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: AppTheme.accentCrimson,
              content: Text('Cover art must be JPG, PNG, or WEBP.'),
            ),
          );
        }
        return;
      }

      final String? safePath = kIsWeb ? null : file.path;
      Uint8List? bytes = file.bytes;
      if (bytes == null && safePath != null && safePath.isNotEmpty) {
        final File diskFile = File(safePath);
        if (diskFile.existsSync()) {
          bytes = await diskFile.readAsBytes();
        }
      }

      final int effectiveCoverSize = bytes?.length ?? file.size;
      if (effectiveCoverSize <= 0 ||
          effectiveCoverSize > ComplianceConstants.maxCoverImageUploadBytes) {
        if (mounted) {
          const String sizeMsg =
              'Cover photo must be under 5 MB. Please select a smaller image or use Generic Crime Maps Artwork.';
          setState(() {
            _coverRejectionNotice = sizeMsg;
            _useGenericCoverArt = true;
            _selectedCoverFileName = null;
            _selectedCoverMimeType = null;
            _localCoverPath = null;
            _selectedCoverBytes = null;
            _certifiesCleanArtwork = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: AppTheme.accentCrimson,
              content: Text(sizeMsg),
            ),
          );
        }
        return;
      }

      if (bytes != null) {
        if (mounted) {
          setState(() => _isScreeningCover = true);
        }
        final CoverPhotoSafetyResult safety = await ref
            .read(creatorUploadRepositoryProvider)
            .screenCoverPhoto(
              imageBytes: bytes,
              mimeType: coverFmt.mime,
            );
        if (!safety.allowed) {
          final String blockedMsg = safety.reason ??
              'Photo blocked by Crime Maps No-Nudity Policy. Clean generic artwork will be used instead.';
          if (mounted) {
            setState(() {
              _isScreeningCover = false;
              _coverRejectionNotice = blockedMsg;
              _useGenericCoverArt = true;
              _selectedCoverFileName = null;
              _selectedCoverMimeType = null;
              _localCoverPath = null;
              _selectedCoverBytes = null;
              _certifiesCleanArtwork = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppTheme.accentCrimson,
                content: Text(blockedMsg),
              ),
            );
          }
          return;
        }
      }

      if (mounted) {
        setState(() {
          _isScreeningCover = false;
          _useGenericCoverArt = false;
          _coverRejectionNotice = null;
          _certifiesCleanArtwork = false;
          _selectedCoverFileName = file.name;
          _selectedCoverMimeType = coverFmt.mime;
          _localCoverPath = safePath;
          _selectedCoverBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cover art pick error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPickingCover = false;
          _isScreeningCover = false;
        });
      }
    }
  }

  void _selectDemoAudio() {
    final Uint8List wavBytes = generateDemoWavBytes();
    setState(() {
      _selectedAudioFileName = 'atl_midnight_session.wav';
      _selectedAudioMimeType = 'audio/wav';
      _selectedAudioSizeBytes = wavBytes.length;
      _localAudioPath = null;
      _selectedAudioBytes = wavBytes;
      if (_titleController.text.isEmpty) {
        _titleController.text = 'Midnight on Peachtree';
      }
      if (_artistController.text.isEmpty) {
        _artistController.text = 'Peachtree Noir';
      }
    });
  }

  Future<void> _openSignInFlow() async {
    await showAuthSheet(context, requirePublisherContact: true);
    if (!mounted) return;
    final AppUser? signedInUser = ref.read(authControllerProvider).user;
    if (signedInUser != null) {
      if (_artistController.text.trim().isEmpty &&
          signedInUser.displayName.trim().isNotEmpty) {
        _artistController.text = signedInUser.displayName.trim();
      }
      await ref
          .read(creatorPortalControllerProvider.notifier)
          .refreshTracks(artistId: signedInUser.uid);
    }
  }

  Future<void> _submitUpload(CreatorPortalState portalState) async {
    if (!_canUpload) return;

    // Publish Auth & Contact Gate: require both email and phone number when
    // signing in to publish in live mode, or whenever a signed-in publisher
    // is missing their email or phone number.
    final AppUser? currentUser = ref.read(authControllerProvider).user;
    final bool needsLiveSignIn =
        portalState.isLiveFirebaseMode && currentUser == null;
    final bool missingContactOnSignedInUser =
        currentUser != null && !currentUser.hasPublisherContact;

    if (needsLiveSignIn || missingContactOnSignedInUser) {
      await _openSignInFlow();
      if (!mounted) return;
      final AppUser? updatedUser = ref.read(authControllerProvider).user;
      final bool stillBlocked =
          (portalState.isLiveFirebaseMode && updatedUser == null) ||
              (updatedUser != null && !updatedUser.hasPublisherContact);
      if (stillBlocked) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.accentAmber,
            content: Text(
              'Please sign in with both your email and phone number to publish to Indie Stream/Podcast.',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
            ),
          ),
        );
        return;
      }
    }

    final AppUser? authedUser = ref.read(authControllerProvider).user;
    final String city = _cityController.text.trim().isEmpty
        ? 'Atlanta'
        : _cityController.text.trim();
    final String citySlug = city.toLowerCase().replaceAll(' ', '_');
    final String resolvedArtistId = authedUser?.uid ??
        'artist-${_artistController.text.trim().toLowerCase().replaceAll(' ', '-')}';

    final String extraCredits = _isDjGenre
        ? _djResidencyController.text
        : _isProducerGenre
            ? _producerCreditsController.text
            : '';
    final String effectiveTitle = _composeUploadTitle(
      _titleController.text,
      extraCredits,
    );

    final TrackUploadRequest request = TrackUploadRequest(
      artistId: resolvedArtistId,
      artistName: _artistController.text.trim(),
      title: effectiveTitle,
      genre: _selectedGenre,
      citySlug: citySlug,
      cityName: city,
      stateCode: _stateController.text.trim().isEmpty
          ? 'GA'
          : _stateController.text.trim().toUpperCase(),
      zipCode: _zipController.text.trim().isEmpty
          ? '30308'
          : _zipController.text.trim(),
      audioFileName: _selectedAudioFileName ?? 'audio.mp3',
      audioMimeType: _selectedAudioMimeType ?? 'audio/mpeg',
      audioSizeBytes: _selectedAudioSizeBytes,
      localAudioPath: _localAudioPath,
      localCoverPath: _useGenericCoverArt ? null : _localCoverPath,
      owns100Percent: _owns100Percent,
      signedName: _signatureController.text.trim(),
      signedAt: DateTime.now().toUtc(),
      attestationVersion: ComplianceConstants.rightsAttestationVersion,
      influenceMbids: _selectedMentors
          .take(CreatorUploadRepositoryImpl.maxInfluenceMbids)
          .map((m) => m.mbid)
          .toList(growable: false),
    );

    final UploadBinaryPayload binaryPayload = UploadBinaryPayload(
      audioBytes: _selectedAudioBytes,
      coverBytes: _useGenericCoverArt ? null : _selectedCoverBytes,
      coverFileName: _useGenericCoverArt ? null : _selectedCoverFileName,
      coverMimeType: _useGenericCoverArt ? null : _selectedCoverMimeType,
    );

    try {
      final IndieTrack? track = await ref
          .read(creatorPortalControllerProvider.notifier)
          .uploadTrack(request, binaryPayload: binaryPayload);

      if (mounted && track != null) {
        widget.onTrackPublished?.call(track);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentEmerald,
            content: Text(
              'Published "${track.title}" to Indie Stream/Podcast for ${track.cityName} (${track.zipCode})!',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );

        // Reset upload form
        _titleController.clear();
        _mentorSearchController.clear();
        _djResidencyController.clear();
        _producerCreditsController.clear();
        setState(() {
          _selectedAudioFileName = null;
          _selectedAudioMimeType = null;
          _selectedAudioSizeBytes = 0;
          _localAudioPath = null;
          _selectedAudioBytes = null;
          _selectedCoverFileName = null;
          _selectedCoverMimeType = null;
          _localCoverPath = null;
          _selectedCoverBytes = null;
          _useGenericCoverArt = false;
          _certifiesCleanArtwork = false;
          _coverRejectionNotice = null;
          _owns100Percent = false;
          _selectedMentors.clear();
        });
      }
    } on CreatorAuthRequiredException {
      if (mounted) {
        await _openSignInFlow();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accentCrimson,
            content: Text(
              e
                  .toString()
                  .replaceFirst('RightsWarrantyViolationException: ', '')
                  .replaceFirst('TrackUploadException: ', '')
                  .replaceFirst('Exception: ', ''),
            ),
          ),
        );
      }
    }
  }

  void _openBoostSheet(IndieTrack track) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return ArtistBoostSheet(
          track: track,
          onBoostPurchased:
              (String trackId, String targetZip, DateTime boostedUntil) {
            unawaited(
              ref
                  .read(creatorPortalControllerProvider.notifier)
                  .updateTrackBoost(
                    trackId: trackId,
                    targetZip: targetZip,
                    boostedUntil: boostedUntil,
                  ),
            );
            widget.onTrackBoosted?.call(trackId, targetZip, boostedUntil);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<CreatorPortalState> portalAsync =
        ref.watch(creatorPortalControllerProvider);
    final AppUser? authUser = ref.watch(
      authControllerProvider.select((AuthUiState s) => s.user),
    );

    // Refresh published catalog whenever Firebase Auth session changes.
    ref.listen<String?>(
      authControllerProvider.select((AuthUiState s) => s.user?.uid),
      (String? previousUid, String? nextUid) {
        if (previousUid != nextUid) {
          unawaited(
            ref
                .read(creatorPortalControllerProvider.notifier)
                .refreshTracks(artistId: nextUid ?? ''),
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Creator Portal',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Indie Stream/Podcast Distribution',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: <Widget>[
          const AccountActionChip(),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accentPurple.withValues(alpha: 0.5),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.verified, size: 14, color: AppTheme.accentPurple),
                SizedBox(width: 4),
                Text(
                  '100% Indie',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: portalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object err, StackTrace st) => Center(
          child: Text(
            'Error loading portal: $err',
            style: const TextStyle(color: AppTheme.accentCrimson),
          ),
        ),
        data: (CreatorPortalState state) {
          final bool needsSignIn =
              state.isLiveFirebaseMode && authUser == null;
          final bool needsPublisherContact =
              authUser != null && !authUser.hasPublisherContact;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (needsSignIn) ...<Widget>[
                        _buildAuthGateCard(missingContactOnly: false),
                        const SizedBox(height: 16),
                      ] else if (needsPublisherContact) ...<Widget>[
                        _buildAuthGateCard(missingContactOnly: true),
                        const SizedBox(height: 16),
                      ],
                      _buildUploadCard(
                        state,
                        needsSignIn: needsSignIn,
                        needsPublisherContact: needsPublisherContact,
                      ),
                      const SizedBox(height: 24),
                      _buildPublishedTracksHeader(
                        state.publishedTracks.length,
                        isCommunityView: needsSignIn,
                      ),
                      const SizedBox(height: 12),
                      _buildPublishedTracksList(state.publishedTracks),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAuthGateCard({required bool missingContactOnly}) {
    final Color accentColor =
        missingContactOnly ? AppTheme.accentAmber : AppTheme.accentCyan;
    return Container(
      key: const Key('creator_auth_gate_card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            accentColor.withValues(alpha: 0.14),
            AppTheme.surfaceDark,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            missingContactOnly
                ? Icons.contact_phone_outlined
                : Icons.lock_person_rounded,
            color: accentColor,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  missingContactOnly
                      ? 'Email & phone number required to publish'
                      : 'Sign in with your email and phone number to publish',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  missingContactOnly
                      ? 'Add your phone number and confirm your email address '
                          'before publishing to Indie Stream/Podcast. Your phone '
                          'number is stored privately on your account and never '
                          'shown publicly.'
                      : 'Authenticate with your email and phone number so your '
                          '100% Indie rights warranty and uploaded audio link '
                          'directly to your creator account. Your phone number '
                          'stays private and is never shown on public tracks.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  key: missingContactOnly
                      ? const Key('creator_add_phone_button')
                      : const Key('creator_sign_in_button'),
                  onPressed: () => unawaited(_openSignInFlow()),
                  icon: Icon(
                    missingContactOnly
                        ? Icons.phone_outlined
                        : Icons.login_rounded,
                    size: 16,
                  ),
                  label: Text(
                    missingContactOnly
                        ? 'Add Phone Number to Publish'
                        : 'Sign In to Publish',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard(
    CreatorPortalState state, {
    required bool needsSignIn,
    required bool needsPublisherContact,
  }) {
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm');
    final String formattedDate = formatter.format(DateTime.now().toUtc());
    final int progressPct = (state.uploadProgress * 100).round().clamp(0, 100);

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
            const Row(
              children: <Widget>[
                Icon(Icons.cloud_upload_outlined, color: AppTheme.accentCyan),
                SizedBox(width: 8),
                Text(
                  'Publish New Track',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Distribute your original music or podcast directly to listeners '
              'on Indie Stream/Podcast in your neighborhood.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const Divider(height: 24, color: AppTheme.borderSubtle),

            // Audio Picker Section
            const Text(
              '1. Master Audio File (MP3, WAV, or M4A)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentCyan,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (_selectedAudioFileName != null)
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.audio_file,
                          color: AppTheme.accentEmerald,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _selectedAudioFileName!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${(_selectedAudioSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB • ${_selectedAudioMimeType ?? 'audio/mpeg'}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            setState(() {
                              _selectedAudioFileName = null;
                              _selectedAudioMimeType = null;
                              _selectedAudioSizeBytes = 0;
                              _localAudioPath = null;
                              _selectedAudioBytes = null;
                            });
                          },
                        ),
                      ],
                    )
                  else
                    const Text(
                      'No audio file selected yet. Supports MP3, WAV, or M4A (max 25 MB).',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      OutlinedButton.icon(
                        key: const Key('creator_pick_file_button'),
                        icon: _isPickingAudio
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.folder_open, size: 16),
                        label: const Text('Pick MP3 / WAV / M4A'),
                        onPressed: _isPickingAudio ? null : _pickAudioFile,
                      ),
                      TextButton.icon(
                        key: const Key('creator_demo_audio_button'),
                        icon: const Icon(
                          Icons.flash_on,
                          size: 16,
                          color: AppTheme.accentAmber,
                        ),
                        label: const Text(
                          'Use Demo WAV Audio',
                          style: TextStyle(
                            color: AppTheme.accentAmber,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: _selectDemoAudio,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildDjClaimCalloutBanner(),
            const SizedBox(height: 10),
            _buildProducerClaimCalloutBanner(),
            const SizedBox(height: 12),

            // Cover Art Picker & Photo Safety / No-Nudity Settings
            Container(
              key: const Key('creator_photo_safety_card'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _coverRejectionNotice != null
                      ? AppTheme.accentCrimson.withValues(alpha: 0.7)
                      : AppTheme.borderSubtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.verified_user_outlined,
                        color: AppTheme.accentEmerald,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Photo Safety & No-Nudity Settings',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        key: const Key('creator_no_nudity_badge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentEmerald.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color:
                                AppTheme.accentEmerald.withValues(alpha: 0.55),
                          ),
                        ),
                        child: const Text(
                          'NO-NUDITY FILTER ON',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: AppTheme.accentEmerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Nudity, adult, and sexually explicit photos are strictly prohibited '
                    '(max 5 MB). Every custom cover photo is screened automatically by '
                    'SafeSearch — flagged images are blocked and replaced with generic '
                    'Crime Maps artwork.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    key: const Key('creator_generic_cover_switch'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeThumbColor: AppTheme.accentCyan,
                    title: const Text(
                      'Use Generic Crime Maps Artwork (Safe Mode)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: const Text(
                      'Skip custom photo upload and publish with clean official Crime Maps cover art',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    value: _useGenericCoverArt,
                    onChanged: (bool value) {
                      setState(() {
                        _useGenericCoverArt = value;
                        if (value) {
                          _selectedCoverFileName = null;
                          _selectedCoverMimeType = null;
                          _localCoverPath = null;
                          _selectedCoverBytes = null;
                          _certifiesCleanArtwork = false;
                        }
                      });
                    },
                  ),
                  if (_coverRejectionNotice != null) ...<Widget>[
                    const SizedBox(height: 6),
                    Container(
                      key: const Key('creator_cover_blocked_banner'),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentCrimson.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.accentCrimson.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.block_rounded,
                            color: AppTheme.accentCrimson,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _coverRejectionNotice!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.accentCrimson,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: 16, color: AppTheme.borderSubtle),
                  Row(
                    children: <Widget>[
                      if (_selectedCoverBytes != null && !_useGenericCoverArt)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            _selectedCoverBytes!,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDark,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _useGenericCoverArt
                                  ? AppTheme.accentCyan.withValues(alpha: 0.6)
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Icon(
                            _useGenericCoverArt
                                ? Icons.graphic_eq_rounded
                                : Icons.image_outlined,
                            color: _useGenericCoverArt
                                ? AppTheme.accentCyan
                                : AppTheme.textSecondary,
                            size: 20,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _useGenericCoverArt
                                  ? 'Official Generic Crime Maps Cover Art'
                                  : (_selectedCoverFileName ??
                                      'Cover Art (Optional — Clean JPG, PNG, WEBP)'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: (_selectedCoverFileName != null ||
                                        _useGenericCoverArt)
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: (_selectedCoverFileName != null ||
                                        _useGenericCoverArt)
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isScreeningCover
                                  ? 'Running automated no-nudity safety scan...'
                                  : _useGenericCoverArt
                                      ? 'Clean branded artwork will be used automatically'
                                      : 'No nudity allowed • Max 5 MB • Shown in Stream & Map Pin',
                              style: TextStyle(
                                fontSize: 11,
                                color: _isScreeningCover
                                    ? AppTheme.accentCyan
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!_useGenericCoverArt && _selectedCoverFileName != null)
                        IconButton(
                          tooltip: 'Remove cover art',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            setState(() {
                              _selectedCoverFileName = null;
                              _selectedCoverMimeType = null;
                              _localCoverPath = null;
                              _selectedCoverBytes = null;
                              _certifiesCleanArtwork = false;
                            });
                          },
                        )
                      else if (!_useGenericCoverArt)
                        OutlinedButton.icon(
                          key: const Key('creator_pick_cover_button'),
                          icon: (_isPickingCover || _isScreeningCover)
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.add_photo_alternate_outlined,
                                  size: 16),
                          label: Text(
                            _isScreeningCover ? 'Scanning...' : 'Add Cover',
                          ),
                          onPressed: (_isPickingCover || _isScreeningCover)
                              ? null
                              : _pickCoverArt,
                        ),
                    ],
                  ),
                  if (_hasCustomCover) ...<Widget>[
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      key: const Key('creator_clean_artwork_checkbox'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: AppTheme.accentEmerald,
                      title: const Text(
                        'I certify this cover photo contains NO nudity, adult, or '
                        'sexually explicit content.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                          height: 1.3,
                        ),
                      ),
                      value: _certifiesCleanArtwork,
                      onChanged: (bool? val) {
                        setState(() => _certifiesCleanArtwork = val ?? false);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metadata Fields
            const Text(
              '2. Stream / Podcast / DJ / Producer Pin Details',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentCyan,
              ),
            ),
            const SizedBox(height: 8),
            _buildCreatorModeSelector(),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('creator_track_title_field'),
              controller: _titleController,
              decoration: InputDecoration(
                labelText: _isDjGenre
                    ? 'DJ Mix / Drop Title'
                    : _isProducerGenre
                        ? 'Beat / Instrumental Title'
                        : 'Track / Episode Title',
                hintText: _isDjGenre
                    ? 'e.g., Magic City Friday Live Set or Zone 6 Drop'
                    : _isProducerGenre
                        ? 'e.g., Midnight 808 Type Beat or Westside Loop Pack'
                        : 'e.g., Midnight Run or ATL True Crime Ep. 1',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('creator_artist_name_field'),
              controller: _artistController,
              decoration: InputDecoration(
                labelText: _isDjGenre
                    ? 'DJ / Crew Name'
                    : _isProducerGenre
                        ? 'Producer / Beatmaker Name'
                        : 'Artist / Podcast Host Name',
                hintText: _isDjGenre
                    ? 'e.g., DJ Smooth ATL or Crew Collective'
                    : _isProducerGenre
                        ? 'e.g., Metro Keys or Zone 6 Productions'
                        : 'e.g., Zone 6 Collective',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('creator_genre_dropdown'),
              initialValue: _selectedGenre,
              decoration:
                  const InputDecoration(labelText: 'Category / Genre'),
              dropdownColor: AppTheme.surfaceElevated,
              items: _genres.map((String genre) {
                return DropdownMenuItem<String>(
                  value: genre,
                  child: Text(genre),
                );
              }).toList(),
              onChanged: (String? value) {
                if (value != null) {
                  setState(() => _selectedGenre = value);
                }
              },
            ),
            if (_isDjGenre) ...<Widget>[
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey<String>('creator-dj-residency-field'),
                controller: _djResidencyController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'DJ Residency / Club / Booking Info (Optional)',
                  hintText: 'e.g., Fridays at Compound • @djhandle • Booking Info',
                  prefixIcon: Icon(
                    Icons.headphones_rounded,
                    size: 18,
                    color: Color(0xFFA78BFA),
                  ),
                  counterText: '',
                ),
              ),
            ],
            if (_isProducerGenre) ...<Widget>[
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey<String>('creator-producer-credits-field'),
                controller: _producerCreditsController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Producer Tag / Studio / Beat Store (Optional)',
                  hintText:
                      'e.g., Produced by @tag • Patchwerk Studio • BeatStars',
                  prefixIcon: Icon(
                    Icons.piano_rounded,
                    size: 18,
                    color: AppTheme.accentAmber,
                  ),
                  counterText: '',
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    key: const Key('creator_city_field'),
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    key: const Key('creator_state_field'),
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    key: const Key('creator_zip_field'),
                    controller: _zipController,
                    decoration: const InputDecoration(labelText: 'ZIP Code'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // HipHop Family Tree Mentors ("Claim Your Lineage") section
            Container(
              key: const Key('creator_lineage_card'),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedMentors.isNotEmpty
                      ? AppTheme.accentCyan.withValues(alpha: 0.65)
                      : AppTheme.borderSubtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.account_tree_rounded,
                        color: AppTheme.accentCyan,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      const Expanded(
                        child: Text(
                          'HipHop Family Tree Mentors (Optional — up to 3)',
                          style: TextStyle(
                            fontSize: 12.8,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${_selectedMentors.length}/${CreatorUploadRepositoryImpl.maxInfluenceMbids}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tag up to 3 artists who inspired your sound so your drop appears in their Next-Gen Local Indie Descendants stream. Influence ≠ endorsement or affiliation.',
                    style: TextStyle(
                      fontSize: 11.2,
                      color: AppTheme.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  if (_selectedMentors.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _selectedMentors.map((mentor) {
                        return InputChip(
                          key: Key('creator_selected_mentor_chip_${mentor.mbid}'),
                          avatar: const Icon(
                            Icons.account_tree_rounded,
                            size: 14,
                            color: AppTheme.accentCyan,
                          ),
                          label: Text(
                            mentor.origin.isNotEmpty
                                ? '${mentor.name} (${mentor.origin})'
                                : mentor.name,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          backgroundColor:
                              AppTheme.accentCyan.withValues(alpha: 0.14),
                          side: BorderSide(
                            color: AppTheme.accentCyan.withValues(alpha: 0.6),
                          ),
                          deleteIconColor: AppTheme.accentCyan,
                          onDeleted: () => _removeMentor(mentor.mbid),
                        );
                      }).toList(growable: false),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const Key('creator_mentor_search_field'),
                    controller: _mentorSearchController,
                    enabled: _selectedMentors.length <
                        CreatorUploadRepositoryImpl.maxInfluenceMbids,
                    decoration: InputDecoration(
                      labelText: _selectedMentors.length >=
                              CreatorUploadRepositoryImpl.maxInfluenceMbids
                          ? 'Maximum 3 mentors selected'
                          : 'Search Legends & Roots (e.g., OutKast, 2Pac, DJ Screw)',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      isDense: true,
                    ),
                  ),
                  if (_selectedMentors.length <
                      CreatorUploadRepositoryImpl.maxInfluenceMbids) ...<Widget>[
                    const SizedBox(height: 8),
                    Builder(
                      builder: (BuildContext ctx) {
                        final suggestions = _mentorSuggestions();
                        if (suggestions.isEmpty) {
                          return const Text(
                            'No matching artists found in the Roots catalog.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          );
                        }
                        return Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: suggestions.map((RootsArtist artist) {
                            return ActionChip(
                              key: Key(
                                'creator_mentor_suggestion_${artist.mbid}',
                              ),
                              backgroundColor: AppTheme.surfaceDark,
                              side: const BorderSide(
                                color: AppTheme.borderSubtle,
                              ),
                              avatar: const Icon(
                                Icons.add_rounded,
                                size: 14,
                                color: AppTheme.accentAmber,
                              ),
                              label: Text(
                                '${artist.name} • ${artist.originCity}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () => _addMentor(artist),
                            );
                          }).toList(growable: false),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Mandatory Rights Warranty Card
            Container(
              key: const Key('creator_rights_warranty_card'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _owns100Percent
                      ? AppTheme.accentEmerald
                      : AppTheme.accentAmber.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Icon(Icons.gavel, color: AppTheme.accentAmber, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mandatory Rights Warranty & DMCA Safe Harbor',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    key: const Key('creator_warranty_checkbox'),
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppTheme.accentEmerald,
                    title: const Text(
                      'I warrant and attest that I own 100% of the master recording and '
                      'publishing rights to this audio and have not assigned exclusive '
                      'distribution rights to any third-party label or publisher.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        height: 1.35,
                      ),
                    ),
                    value: _owns100Percent,
                    onChanged: (bool? val) {
                      setState(() => _owns100Percent = val ?? false);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('creator_signature_field'),
                    controller: _signatureController,
                    decoration: const InputDecoration(
                      labelText: 'Typed Legal Electronic Signature',
                      hintText: 'Type your full legal name (e.g., Marcus Vance)',
                      helperText: 'Required for DMCA Safe Harbor attestation',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        'Attestation: ${ComplianceConstants.rightsAttestationVersion}',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        'Date: $formattedDate UTC',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Upload Progress Indicator
            if (state.isUploading) ...<Widget>[
              Container(
                key: const Key('creator_upload_progress_bar'),
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            state.uploadStatusMessage ?? 'Uploading audio...',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '$progressPct%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accentCyan,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: state.uploadProgress > 0
                            ? state.uploadProgress
                            : null,
                        minHeight: 6,
                        backgroundColor: AppTheme.surfaceDark,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Error Message Display
            if (state.uploadError != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentCrimson.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.accentCrimson),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.error_outline,
                      color: AppTheme.accentCrimson,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.uploadError!,
                        style: const TextStyle(
                          color: AppTheme.accentCrimson,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Upload Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                key: const Key('creator_upload_submit_button'),
                icon: state.isUploading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF06131F),
                        ),
                      )
                    : Icon(
                        needsSignIn
                            ? Icons.login_rounded
                            : needsPublisherContact
                                ? Icons.contact_phone_outlined
                                : Icons.publish,
                      ),
                label: Text(
                  state.isUploading
                      ? 'Uploading $progressPct%...'
                      : needsSignIn
                          ? 'Sign In & Publish to Indie Stream/Podcast'
                          : needsPublisherContact
                              ? 'Add Phone Number & Publish'
                              : 'Certify Rights & Publish to Indie Stream/Podcast',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: (_canUpload && !state.isUploading)
                    ? () => unawaited(_submitUpload(state))
                    : null,
              ),
            ),
            if (!_canUpload)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(
                    !_owns100Percent
                        ? 'Check 100% rights warranty box to enable upload'
                        : !_isCoverSafetyValid
                            ? 'Check the No-Nudity photo certification box (or enable Generic Artwork) to enable upload'
                            : _signatureController.text.trim().length < 2
                                ? 'Type legal electronic signature to enable upload'
                                : _selectedAudioFileName == null
                                    ? 'Select MP3/WAV/M4A audio file to enable upload'
                                    : 'Enter track/episode title and artist/host name to enable upload',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDjClaimCalloutBanner() {
    return _buildPinClaimCalloutBanner(
      bannerKey: const Key('creator_dj_callout_banner'),
      toggleKey: const Key('creator_dj_banner_toggle'),
      isActive: _isDjGenre,
      icon: Icons.album_rounded,
      heading: 'CLAIM YOUR GLOWING DJ PIN',
      activeLabel: 'DJ MODE ON',
      inactiveLabel: 'SELECT DJ MODE',
      body: 'DJ in Atlanta, NYC, LA, Chicago, Detroit, Memphis, Houston, '
          'Dallas, Miami or Philly? Upload a clean 100%-owned mix or '
          'drop + your DJ photo to claim a live Glowing DJ Pin on the '
          'HipHop Map!',
      accentColor: const Color(0xFF8B5CF6),
      lightColor: const Color(0xFFC4B5FD),
      gradientColors: const <Color>[
        Color(0xFF1F123B),
        Color(0xFF130D26),
      ],
      onSelectMode: () {
        if (!_isDjGenre) {
          setState(() => _selectedGenre = _djGenres.first);
        }
      },
    );
  }

  Widget _buildProducerClaimCalloutBanner() {
    return _buildPinClaimCalloutBanner(
      bannerKey: const ValueKey<String>('creator_producer_callout_banner'),
      toggleKey: const Key('creator_producer_banner_toggle'),
      isActive: _isProducerGenre,
      icon: Icons.piano_rounded,
      heading: 'CLAIM YOUR GLOWING PRODUCER PIN',
      activeLabel: 'PRODUCER MODE ON',
      inactiveLabel: 'SELECT PRODUCER MODE',
      body: 'Producer in Atlanta, NYC, LA, Chicago, Detroit, Memphis, '
          'Houston, Dallas, Miami or Philly? Upload a 100%-owned beat or '
          'instrumental + your producer photo to claim a live Glowing '
          'Producer Pin on the HipHop Map!',
      accentColor: AppTheme.accentAmber,
      lightColor: const Color(0xFFFDE68A),
      gradientColors: const <Color>[
        Color(0xFF2B1D06),
        Color(0xFF1A1104),
      ],
      onSelectMode: () {
        if (!_isProducerGenre) {
          setState(() => _selectedGenre = _producerGenres.first);
        }
      },
    );
  }

  Widget _buildPinClaimCalloutBanner({
    required Key bannerKey,
    required Key toggleKey,
    required bool isActive,
    required IconData icon,
    required String heading,
    required String activeLabel,
    required String inactiveLabel,
    required String body,
    required Color accentColor,
    required Color lightColor,
    required List<Color> gradientColors,
    required VoidCallback onSelectMode,
  }) {
    return Container(
      key: bannerKey,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? accentColor : accentColor.withValues(alpha: 0.65),
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accentColor.withValues(alpha: 0.6)),
            ),
            child: Icon(
              icon,
              color: lightColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        heading,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: lightColor,
                        ),
                      ),
                    ),
                    InkWell(
                      key: toggleKey,
                      borderRadius: BorderRadius.circular(999),
                      onTap: onSelectMode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppTheme.accentCyan.withValues(alpha: 0.2)
                              : accentColor.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isActive
                                ? AppTheme.accentCyan
                                : lightColor.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Text(
                          isActive ? activeLabel : inactiveLabel,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isActive ? AppTheme.accentCyan : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textPrimary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorModeSelector() {
    const Color violetAccent = Color(0xFF8B5CF6);
    const Color violetLight = Color(0xFFDDD6FE);
    const Color producerGold = Color(0xFFFDE68A);
    final bool isMusicMode =
        !_isDjGenre && !_isProducerGenre && !_isPodcastSelected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            ChoiceChip(
              key: const Key('creator_mode_music'),
              avatar: Icon(
                Icons.music_note_rounded,
                size: 16,
                color: isMusicMode
                    ? const Color(0xFF06131F)
                    : AppTheme.accentCyan,
              ),
              label: const Text('Music'),
              selected: isMusicMode,
              selectedColor: AppTheme.accentCyan,
              backgroundColor: AppTheme.surfaceElevated,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isMusicMode
                    ? const Color(0xFF06131F)
                    : AppTheme.textPrimary,
              ),
              onSelected: (_) {
                if (!isMusicMode) {
                  setState(() => _selectedGenre = _musicGenres.first);
                }
              },
            ),
            ChoiceChip(
              key: const Key('creator_mode_podcast'),
              avatar: Icon(
                Icons.podcasts_rounded,
                size: 16,
                color: _isPodcastSelected
                    ? const Color(0xFF06131F)
                    : AppTheme.accentEmerald,
              ),
              label: const Text('Podcast'),
              selected: _isPodcastSelected,
              selectedColor: AppTheme.accentEmerald,
              backgroundColor: AppTheme.surfaceElevated,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _isPodcastSelected
                    ? const Color(0xFF06131F)
                    : AppTheme.textPrimary,
              ),
              onSelected: (_) {
                if (!_isPodcastSelected) {
                  setState(() => _selectedGenre = _podcastGenres.first);
                }
              },
            ),
            ChoiceChip(
              key: const Key('creator_mode_dj'),
              avatar: Icon(
                Icons.album_rounded,
                size: 16,
                color: _isDjGenre ? Colors.white : violetLight,
              ),
              label: const Text('DJ / Mixtape / Club Set'),
              selected: _isDjGenre,
              selectedColor: violetAccent,
              backgroundColor: const Color(0xFF1A1132),
              side: BorderSide(
                color: _isDjGenre
                    ? violetLight
                    : violetAccent.withValues(alpha: 0.55),
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: _isDjGenre ? Colors.white : violetLight,
              ),
              onSelected: (_) {
                if (!_isDjGenre) {
                  setState(() => _selectedGenre = _djGenres.first);
                }
              },
            ),
            ChoiceChip(
              key: const Key('creator_mode_producer'),
              avatar: Icon(
                Icons.piano_rounded,
                size: 16,
                color:
                    _isProducerGenre ? const Color(0xFF1A1100) : producerGold,
              ),
              label: const Text('Producer / Beats'),
              selected: _isProducerGenre,
              selectedColor: AppTheme.accentAmber,
              backgroundColor: const Color(0xFF241905),
              side: BorderSide(
                color: _isProducerGenre
                    ? producerGold
                    : AppTheme.accentAmber.withValues(alpha: 0.55),
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color:
                    _isProducerGenre ? const Color(0xFF1A1100) : producerGold,
              ),
              onSelected: (_) {
                if (!_isProducerGenre) {
                  setState(() => _selectedGenre = _producerGenres.first);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildQuickCategoryChips(
          categories: _djGenres,
          keyPrefix: 'creator_dj_category_',
          accentColor: violetAccent,
          lightColor: violetLight,
          selectedTextColor: Colors.white,
        ),
        const SizedBox(height: 6),
        _buildQuickCategoryChips(
          categories: _producerGenres,
          keyPrefix: 'creator_producer_category_',
          accentColor: AppTheme.accentAmber,
          lightColor: producerGold,
          selectedTextColor: const Color(0xFFFFFBEB),
        ),
      ],
    );
  }

  Widget _buildQuickCategoryChips({
    required List<String> categories,
    required String keyPrefix,
    required Color accentColor,
    required Color lightColor,
    required Color selectedTextColor,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: categories.map((String category) {
        final bool selected = _selectedGenre == category;
        return ChoiceChip(
          key: Key('$keyPrefix$category'),
          label: Text(category),
          selected: selected,
          selectedColor: accentColor.withValues(alpha: 0.34),
          backgroundColor: AppTheme.surfaceElevated,
          side: BorderSide(
            color: selected
                ? lightColor
                : accentColor.withValues(alpha: 0.42),
          ),
          labelStyle: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? selectedTextColor : lightColor,
          ),
          onSelected: (_) {
            setState(() => _selectedGenre = category);
          },
        );
      }).toList(growable: false),
    );
  }

  Widget _buildPublishedTracksHeader(
    int count, {
    required bool isCommunityView,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.queue_music,
              color: AppTheme.accentAmber,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isCommunityView
                  ? 'Active Indie Streams ($count)'
                  : 'Your Published Tracks ($count)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        const Text(
          'Indie Stream/Podcast',
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.accentEmerald,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPublishedTracksList(List<IndieTrack> tracks) {
    if (tracks.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: const Center(
          child: Text(
            'No published streams yet. Upload your first indie track or podcast above.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tracks.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final IndieTrack track = tracks[index];
        final bool isBoosted = track.boostedUntil != null &&
            track.boostedUntil!.isAfter(DateTime.now());
        final bool isPodcast = isPodcastGenre(track.genre);
        final bool isDjTrack = _djGenres.contains(track.genre);
        final bool isProducerTrack = _producerGenres.contains(track.genre);
        final IconData trackIcon = isPodcast
            ? Icons.podcasts
            : isDjTrack
                ? Icons.album_rounded
                : isProducerTrack
                    ? Icons.piano_rounded
                    : Icons.music_note;
        final Color trackIconColor = isDjTrack
            ? const Color(0xFFA78BFA)
            : isProducerTrack
                ? AppTheme.accentAmber
                : AppTheme.accentCyan;

        return Card(
          color: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isBoosted ? AppTheme.accentAmber : AppTheme.borderSubtle,
              width: isBoosted ? 1.5 : 1.0,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (track.coverArtUrl.trim().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: track.coverArtUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            width: 44,
                            height: 44,
                            color: AppTheme.surfaceElevated,
                            child: Icon(trackIcon, color: trackIconColor),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(trackIcon, color: trackIconColor),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            track.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '${track.artistName} • ${track.genre}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isBoosted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppTheme.accentAmber),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.bolt,
                              color: AppTheme.accentAmber,
                              size: 14,
                            ),
                            SizedBox(width: 2),
                            Text(
                              'BOOSTED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.accentAmber,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${track.cityName}, ${track.stateCode} (${track.zipCode})',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.play_arrow,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    Text(
                      ' ${track.playCount} plays',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16, color: AppTheme.borderSubtle),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Warranty: ${track.rightsWarranty.signedName}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      key: Key('boost_button_${track.id}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentAmber,
                        foregroundColor: const Color(0xFF1A1100),
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: const Icon(Icons.rocket_launch, size: 14),
                      label: Text(
                        isBoosted ? 'Boost Active' : 'Boost to City / ZIP',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () => _openBoostSheet(track),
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
}
