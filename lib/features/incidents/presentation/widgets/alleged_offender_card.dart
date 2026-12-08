import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/config/compliance_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/incident_model.dart';

/// Displays public county booking details with mandatory legal protections:
/// - Always renders the visible Presumed Innocent disclaimer
/// - Displays the automatic 45-day TTL expiry window
/// - Provides a 100% FREE "Request Record Removal / Expungement" action
/// - Replaces personal details with a clear notice when [AllegedOffender.redacted] is true
class AllegedOffenderCard extends StatelessWidget {
  const AllegedOffenderCard({
    super.key,
    required this.offender,
    this.onRequestRemoval,
  });

  final AllegedOffender offender;
  final VoidCallback? onRequestRemoval;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('MMM d, yyyy • h:mm a');
    final expiryFormatter = DateFormat('MMM d, yyyy');
    final effectiveDisclaimer = offender.disclaimer.isNotEmpty
        ? offender.disclaimer
        : ComplianceConstants.presumedInnocentDisclaimer;
    final daysRemaining = offender.expiresAt
        .toUtc()
        .difference(DateTime.now().toUtc())
        .inDays
        .clamp(0, ComplianceConstants.bookingTtlDays);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.gavel_rounded,
                size: 18,
                color: AppTheme.accentAmber,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Public Arrest / Booking Record',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  '${ComplianceConstants.bookingTtlDays}-Day TTL • Exp ${expiryFormatter.format(offender.expiresAt.toLocal())}',
                  style: const TextStyle(
                    color: AppTheme.accentCyan,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // MANDATORY visible Presumed Innocent disclaimer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentAmber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.accentAmber.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppTheme.accentAmber,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    effectiveDisclaimer,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (offender.redacted) ...<Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentEmerald.withValues(alpha: 0.45),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.verified_user_outlined,
                    size: 20,
                    color: AppTheme.accentEmerald,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Booking Record Redacted',
                          style: TextStyle(
                            color: AppTheme.accentEmerald,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Name, photo, and charge details have been redacted pending free expungement or removal verification.',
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
            ),
          ] else ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _BookingPhotoAvatar(
                  photoUrl: offender.bookingPhotoUrl,
                  offenderName: offender.name,
                  sourceAgency: offender.sourceAgency,
                  disclaimer: effectiveDisclaimer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        offender.name,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Booked: ${dateFormatter.format(offender.bookingDate.toLocal())}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Source: ${offender.sourceAgency}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Auto-deletes in $daysRemaining days (${ComplianceConstants.bookingTtlDays}-day automatic expiry)',
                        style: const TextStyle(
                          color: AppTheme.accentCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (offender.charges.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              const Text(
                'Alleged Charge Summary',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 6),
              ...offender.charges.map(
                (String charge) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        '• ',
                        style: TextStyle(
                          color: AppTheme.accentAmber,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          charge,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 12.5,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onRequestRemoval,
                icon: const Icon(Icons.remove_circle_outline_rounded, size: 18),
                label: const Text('Request Record Removal / Expungement'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.accentEmerald,
                  side: BorderSide(
                    color: AppTheme.accentEmerald.withValues(alpha: 0.6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text(
                '100% Free — Never paywalled. Expunged or dismissed records removed promptly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingPhotoAvatar extends StatelessWidget {
  const _BookingPhotoAvatar({
    this.photoUrl,
    required this.offenderName,
    required this.sourceAgency,
    required this.disclaimer,
  });

  final String? photoUrl;
  final String offenderName;
  final String sourceAgency;
  final String disclaimer;

  void _openFullSizeDialog(BuildContext context, String rawUrl) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.surfaceElevated,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 28,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppTheme.borderSubtle),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              offenderName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              sourceAgency,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Mandatory Presumed Innocent disclaimer remains visible in modal.
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentAmber.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.accentAmber.withValues(alpha: 0.48),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppTheme.accentAmber,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            disclaimer,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 320,
                      color: AppTheme.surfaceDark,
                      child: InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 3.0,
                        child: _ResilientMugshotImage(
                          rawPhotoUrl: rawUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text(
                      'Close Photo',
                      style: TextStyle(
                        color: AppTheme.accentCyan,
                        fontWeight: FontWeight.w700,
                      ),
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

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = (photoUrl ?? '').trim();
    final hasUrl = trimmedUrl.isNotEmpty;

    final avatarBox = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 76,
        height: 92,
        color: AppTheme.surfaceDark,
        child: hasUrl
            ? Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  _ResilientMugshotImage(
                    rawPhotoUrl: trimmedUrl,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.zoom_in_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            : const _FallbackBookingAvatar(),
      ),
    );

    if (!hasUrl) {
      return avatarBox;
    }

    return Semantics(
      button: true,
      label: 'Inspect full-size public booking photo',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openFullSizeDialog(context, trimmedUrl),
          child: avatarBox,
        ),
      ),
    );
  }
}

/// Renders a public mugshot photo proxy-first (`forceProxy: true`) and
/// gracefully falls back to the raw source URL before displaying
/// [_FallbackBookingAvatar] if the proxy fails.
class _ResilientMugshotImage extends StatefulWidget {
  const _ResilientMugshotImage({
    required this.rawPhotoUrl,
    required this.fit,
  });

  final String rawPhotoUrl;
  final BoxFit fit;

  @override
  State<_ResilientMugshotImage> createState() => _ResilientMugshotImageState();
}

class _ResilientMugshotImageState extends State<_ResilientMugshotImage> {
  late List<String> _candidates;
  int _attemptIndex = 0;
  bool _isAdvancing = false;

  @override
  void initState() {
    super.initState();
    _candidates = _buildCandidateUrls(widget.rawPhotoUrl);
  }

  @override
  void didUpdateWidget(covariant _ResilientMugshotImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rawPhotoUrl != widget.rawPhotoUrl) {
      _candidates = _buildCandidateUrls(widget.rawPhotoUrl);
      _attemptIndex = 0;
      _isAdvancing = false;
    }
  }

  List<String> _buildCandidateUrls(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return const <String>[];
    final primary = AppEnv.resolveMugshotImageUrl(trimmed, forceProxy: true);
    final urls = <String>[primary];
    if (primary != trimmed) {
      urls.add(trimmed);
    } else {
      final unwrapped = AppEnv.unwrapMugshotProxyUrl(trimmed);
      if (unwrapped != null && unwrapped != primary) {
        urls.add(unwrapped);
      }
    }
    return urls;
  }

  void _tryNextCandidate() {
    if (_isAdvancing || _attemptIndex + 1 >= _candidates.length) return;
    _isAdvancing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _attemptIndex += 1;
        _isAdvancing = false;
      });
    });
  }

  Widget _buildErrorWidget() {
    if (_attemptIndex + 1 < _candidates.length) {
      _tryNextCandidate();
      return const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return const _FallbackBookingAvatar();
  }

  @override
  Widget build(BuildContext context) {
    if (_candidates.isEmpty || _attemptIndex >= _candidates.length) {
      return const _FallbackBookingAvatar();
    }

    final currentUrl = _candidates[_attemptIndex];
    if (kIsWeb) {
      return Image.network(
        currentUrl,
        key: ValueKey<String>(currentUrl),
        fit: widget.fit,
        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent? loadingProgress,
        ) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) =>
            _buildErrorWidget(),
      );
    }

    return CachedNetworkImage(
      key: ValueKey<String>(currentUrl),
      imageUrl: currentUrl,
      httpHeaders: const <String, String>{
        'User-Agent': 'CrimeMapsCivicSafety/1.0',
        'Accept': 'image/*',
      },
      fit: widget.fit,
      placeholder: (BuildContext context, String url) => const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (BuildContext context, String url, Object error) =>
          _buildErrorWidget(),
    );
  }
}

class _FallbackBookingAvatar extends StatelessWidget {
  const _FallbackBookingAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border.all(color: AppTheme.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.person_outline_rounded,
            size: 30,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 4),
          Text(
            'No Photo',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
