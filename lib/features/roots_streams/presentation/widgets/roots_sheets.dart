import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/roots_models.dart';
import '../roots_controller.dart';
import 'roots_theme_tokens.dart';

Future<void> _launchExternalHttps(String rawUrl) async {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// Opens the Edge Evidence & Citations modal sheet for [neighbor].
Future<void> showEdgeEvidenceSheet(
  BuildContext context, {
  required RootsArtist centerArtist,
  required EgoNeighbor neighbor,
  required RootsEdgeEvidence evidence,
  required VoidCallback onRecenterOnNeighbor,
}) {
  final color = RootsEdgeVisual.colorFor(neighbor.type);
  final icon = RootsEdgeVisual.iconFor(neighbor.type);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          key: const ValueKey<String>('edge-evidence-sheet'),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: color),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(icon, size: 15, color: color),
                          const SizedBox(width: 6),
                          Text(
                            neighbor.type.label.toUpperCase(),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Confidence ${(neighbor.confidence * 100).round()}%',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '· ${evidence.citations.isNotEmpty ? evidence.citations.length : neighbor.evidenceCount} source(s)',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${centerArtist.name} ↔ ${neighbor.name}',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if ((evidence.workTitle ?? neighbor.workTitle ?? '')
                    .trim()
                    .isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    'Referenced Work: ${evidence.workTitle ?? neighbor.workTitle}',
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (evidence.sampleOffsetSec != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    'Sample cue offset: ${evidence.sampleOffsetSec}s',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (evidence.citations.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Text(
                      neighbor.evidenceQuoteShort ??
                          'Documented cultural lineage connection (${neighbor.source}).',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  )
                else
                  for (final citation in evidence.citations)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if ((citation.quote ?? '').trim().isNotEmpty) ...<Widget>[
                            Text(
                              '“${citation.quote!.trim()}”',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 13,
                                height: 1.4,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Row(
                            children: <Widget>[
                              Icon(
                                citation.verifiedByHuman
                                    ? Icons.verified_rounded
                                    : Icons.link_rounded,
                                size: 15,
                                color: citation.verifiedByHuman
                                    ? AppTheme.accentEmerald
                                    : AppTheme.accentCyan,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  citation.source,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    unawaited(_launchExternalHttps(citation.url)),
                                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                label: const Text('Source ↗'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onRecenterOnNeighbor();
                    },
                    icon: const Icon(Icons.hub_rounded, size: 18),
                    label: Text('Center Tree on ${neighbor.name}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Bottom sheet displaying all neighbors when a bucket exceeds the 8-node cap.
Future<void> showNeighborsOverflowSheet(
  BuildContext context, {
  required String title,
  required List<EgoNeighbor> neighbors,
  required void Function(EgoNeighbor neighbor) onSelectNeighbor,
  required void Function(EgoNeighbor neighbor) onInspectEvidence,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      var filter = '';
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setSheetState) {
          final q = filter.trim().toLowerCase();
          final matches = q.isEmpty
              ? neighbors
              : neighbors
                    .where(
                      (n) =>
                          n.name.toLowerCase().contains(q) ||
                          n.type.label.toLowerCase().contains(q),
                    )
                    .toList(growable: false);

          return DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (BuildContext context, ScrollController scrollController) {
              return SafeArea(
                top: false,
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '$title (${neighbors.length})',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            decoration: const InputDecoration(
                              hintText: 'Filter connections…',
                              prefixIcon: Icon(Icons.search_rounded),
                              isDense: true,
                            ),
                            onChanged: (value) =>
                                setSheetState(() => filter = value),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: matches.length,
                        itemBuilder: (BuildContext context, int index) {
                          final n = matches[index];
                          final color = RootsEdgeVisual.colorFor(n.type);
                          return ListTile(
                            leading: ArtistPortraitAvatar(
                              name: n.name,
                              imageUrl: n.thumbUrl,
                              radius: 20,
                              borderColor: color,
                            ),
                            title: Text(
                              n.name,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${n.type.label}${n.eraLabel != null ? ' · ${n.eraLabel}' : ''}',
                              style: TextStyle(color: color, fontSize: 12),
                            ),
                            trailing: IconButton(
                              tooltip: 'Edge evidence',
                              onPressed: () {
                                Navigator.of(sheetContext).pop();
                                onInspectEvidence(n);
                              },
                              icon: Icon(
                                RootsEdgeVisual.iconFor(n.type),
                                color: color,
                              ),
                            ),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              onSelectNeighbor(n);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    },
  );
}

/// Bookmarks drawer/sheet displaying bookmarked Artists, Songs, Trails,
/// live Sonic DNA slices, Soundtrack playback, and CAP sharing tools.
///
/// Preferred consumer-facing entry point; alias of [showDigitalWristbandSheet].
Future<void> showBookmarksSheet(BuildContext context) =>
    showDigitalWristbandSheet(context);

/// Legacy name kept so existing callers do not break. Opens the Bookmarks
/// sheet.
Future<void> showDigitalWristbandSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (BuildContext sheetContext) {
      return const _DigitalWristbandSheetBody();
    },
  );
}

class _DigitalWristbandSheetBody extends ConsumerWidget {
  const _DigitalWristbandSheetBody();

  static const List<Color> _dnaSliceColors = <Color>[
    AppTheme.accentAmber,
    AppTheme.accentCyan,
    AppTheme.accentPurple,
    AppTheme.accentEmerald,
    RootsEdgeVisual.roseAccent,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rootsControllerProvider);
    final controller = ref.read(rootsControllerProvider.notifier);

    final artists = state.bookmarks.where((b) => b.isArtist).toList();
    final tracks = state.bookmarks.where((b) => b.isTrack).toList();
    final trails = state.bookmarks.where((b) => b.isTrail).toList();
    final dna = state.sonicDna;

    return DraggableScrollableSheet(
      key: const ValueKey<String>('digital-wristband-sheet'),
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (BuildContext context, ScrollController scrollController) {
        return SafeArea(
          top: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.bookmark,
                          color: AppTheme.accentAmber,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Bookmarks & Sonic DNA',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey<String>('wristband-close-button'),
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: <Widget>[
              // Inline Sonic DNA Passport card
              Container(
                key: const ValueKey<String>('sonic-dna-passport-card'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF151E30), Color(0xFF1D172B)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accentAmber.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentAmber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppTheme.accentAmber),
                          ),
                          child: const Text(
                            'SONIC DNA PASSPORT',
                            style: TextStyle(
                              color: AppTheme.accentAmber,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${dna.artistCount} Artists · ${dna.primaryRegion}',
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      dna.summaryLine,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    if (dna.earliestRootName != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        'Earliest Root: ${dna.earliestRootName}'
                        '${dna.earliestRootYear != null ? ' (${dna.earliestRootYear})' : ''}',
                        style: const TextStyle(
                          color: AppTheme.accentEmerald,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    if (dna.slices.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      for (var i = 0; i < dna.slices.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      '${dna.slices[i].percent}% ${dna.slices[i].label}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      dna.slices[i].originRegion,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: (dna.slices[i].percent / 100.0).clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  minHeight: 7,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  color: _dnaSliceColors[i % _dnaSliceColors.length],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        ElevatedButton.icon(
                          key: const ValueKey<String>(
                            'wristband-play-soundtrack',
                          ),
                          onPressed: () async {
                            final count =
                                await controller.playWristbandSoundtrack();
                            if (context.mounted && count == 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Save tracks or stay online to load 30s Apple Music previews.',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Play My Soundtrack'),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey<String>(
                            'wristband-generate-dna-poster',
                          ),
                          onPressed: state.isCreatingShareCard
                              ? null
                              : () async {
                                  final result = await controller
                                      .createShareableCard(isDna: true);
                                  await Clipboard.setData(
                                    ClipboardData(text: result.shareUrl),
                                  );
                                },
                          icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                          label: const Text(
                            'Generate Sonic DNA Passport Poster',
                          ),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey<String>('wristband-share-trail'),
                          onPressed: state.isCreatingShareCard
                              ? null
                              : () async {
                                  final result = await controller
                                      .createShareableCard(isDna: false);
                                  await Clipboard.setData(
                                    ClipboardData(text: result.shareUrl),
                                  );
                                },
                          icon: const Icon(Icons.share_rounded, size: 16),
                          label: const Text('Share Trail'),
                        ),
                      ],
                    ),
                    if (state.isCreatingShareCard)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                    if (state.lastShareResult != null) ...<Widget>[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceDark,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppTheme.accentEmerald.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (state.shareStatusMessage != null)
                              Text(
                                state.shareStatusMessage!,
                                style: const TextStyle(
                                  color: AppTheme.accentEmerald,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            const SizedBox(height: 4),
                            SelectableText(
                              state.lastShareResult!.shareUrl,
                              style: const TextStyle(
                                color: AppTheme.accentCyan,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                ActionChip(
                                  avatar: const Icon(Icons.copy_rounded, size: 15),
                                  label: const Text('Copy Link'),
                                  onPressed: () {
                                    unawaited(
                                      Clipboard.setData(
                                        ClipboardData(
                                          text: state.lastShareResult!.shareUrl,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                ActionChip(
                                  avatar: const Icon(Icons.sms_rounded, size: 15),
                                  label: const Text('SMS'),
                                  onPressed: () {
                                    final url = state.lastShareResult!.shareUrl;
                                    final body = Uri.encodeComponent(
                                      'Check out my HipHop Family Tree & Sonic DNA on HipHop Maps: $url',
                                    );
                                    unawaited(
                                      _launchExternalHttps('sms:?body=$body'),
                                    );
                                  },
                                ),
                                ActionChip(
                                  avatar: const Icon(Icons.chat_rounded, size: 15),
                                  label: const Text('WhatsApp'),
                                  onPressed: () {
                                    final url = state.lastShareResult!.shareUrl;
                                    final text = Uri.encodeComponent(
                                      'Check out my HipHop Family Tree & Sonic DNA on HipHop Maps: $url',
                                    );
                                    unawaited(
                                      _launchExternalHttps(
                                        'https://wa.me/?text=$text',
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _BookmarkSection(
                title: 'Bookmarked Artists (${artists.length})',
                bookmarks: artists,
                emptyLabel:
                    'Tap "Bookmark" on any legend to anchor your Sonic DNA.',
                onTapItem: (RootsBookmark b) {
                  Navigator.of(context).pop();
                  final mbid = b.mbid ?? b.id;
                  unawaited(controller.focusArtistByMbid(mbid));
                },
                onRemoveItem: (RootsBookmark b) =>
                    unawaited(controller.removeBookmark(b.id)),
              ),
              const SizedBox(height: 12),
              _BookmarkSection(
                title: 'Bookmarked Songs (${tracks.length})',
                bookmarks: tracks,
                emptyLabel: 'Bookmark any 30s Apple Music preview to add it here.',
                onTapItem: (RootsBookmark b) {
                  final preview = PreviewTrack(
                    id: b.id,
                    title: b.title,
                    artistName: b.subtitle ?? 'Artist',
                    previewUrl: b.previewUrl,
                    storeUrl:
                        b.storeUrl ??
                        'https://music.apple.com/us/search?term=${Uri.encodeComponent(b.title)}',
                    artworkUrl: b.imageUrl,
                    providerTrackId: b.id,
                  );
                  if (preview.hasPlayablePreview) {
                    unawaited(
                      ref
                          .read(rootsPreviewPlaybackProvider.notifier)
                          .playPreview(preview),
                    );
                  } else if (b.storeUrl != null) {
                    unawaited(_launchExternalHttps(b.storeUrl!));
                  }
                },
                onRemoveItem: (RootsBookmark b) =>
                    unawaited(controller.removeBookmark(b.id)),
              ),
              const SizedBox(height: 12),
              _BookmarkSection(
                title: 'Bookmarked Trails (${trails.length})',
                bookmarks: trails,
                emptyLabel:
                'Tap "Bookmark Trail" in the breadcrumb bar to keep lineage paths.',
                onTapItem: (RootsBookmark b) {
                  Navigator.of(context).pop();
                  if (b.mbid != null) {
                    unawaited(controller.focusArtistByMbid(b.mbid!));
                  }
                },
                onRemoveItem: (RootsBookmark b) =>
                    unawaited(controller.removeBookmark(b.id)),
              ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookmarkSection extends StatelessWidget {
  const _BookmarkSection({
    required this.title,
    required this.bookmarks,
    required this.emptyLabel,
    required this.onTapItem,
    required this.onRemoveItem,
  });

  final String title;
  final List<RootsBookmark> bookmarks;
  final String emptyLabel;
  final void Function(RootsBookmark bookmark) onTapItem;
  final void Function(RootsBookmark bookmark) onRemoveItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        if (bookmarks.isEmpty)
          Text(
            emptyLabel,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          )
        else
          for (final b in bookmarks)
            Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: ArtistPortraitAvatar(
                  name: b.title,
                  imageUrl: b.imageUrl,
                  radius: 18,
                  borderColor: b.isArtist
                      ? AppTheme.accentCyan
                      : (b.isTrack
                            ? AppTheme.accentPurple
                            : AppTheme.accentAmber),
                ),
                title: Text(
                  b.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                subtitle: b.subtitle != null
                    ? Text(
                        b.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11.5,
                        ),
                      )
                    : null,
                trailing: IconButton(
                  tooltip: 'Remove',
                  onPressed: () => onRemoveItem(b),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ),
                onTap: () => onTapItem(b),
              ),
            ),
      ],
    );
  }
}

/// Displays mandatory open-data & music licensing credits for the HipHop
/// Family Tree.
Future<void> showMusicDataCreditsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        key: const ValueKey<String>('music-data-credits-dialog'),
        backgroundColor: AppTheme.surfaceDark,
        title: const Text(
          'HipHop Family Tree • Music Data Credits & Licensing',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _CreditEntry(
                title: 'Wikidata (CC0 1.0 Public Domain)',
                detail:
                    'Artist musical lineage links (P737 influenced by, P1066 student of), active decades, and origin cities.',
              ),
              SizedBox(height: 10),
              _CreditEntry(
                title: 'MusicBrainz (CC0)',
                detail:
                    'Canonical artist MBIDs, recording identifiers, and collaborator/member relationships.',
              ),
              SizedBox(height: 10),
              _CreditEntry(
                title: 'Apple iTunes Search & Lookup API',
                detail:
                    '30-second audio previews streamed directly from Apple CDN (zero proxying) with direct Apple Music attribution links.',
              ),
              SizedBox(height: 10),
              _CreditEntry(
                title: 'Wikimedia Commons & Wikipedia (CC BY-SA / PD / CC0)',
                detail:
                    'Licensed historical artist portraits and attributed biographical summaries.',
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

class _CreditEntry extends StatelessWidget {
  const _CreditEntry({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.accentCyan,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
