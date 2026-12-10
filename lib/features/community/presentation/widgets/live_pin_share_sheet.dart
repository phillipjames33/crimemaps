import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/compliance_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../auth/presentation/auth_sheet.dart';
import '../../domain/community_models.dart';
import '../community_controller.dart';

/// Shared clipboard + SMS helpers for distributing live-updating pin links.
class LivePinShareHelper {
  const LivePinShareHelper._();

  /// Builds the `sms:` URI containing the pin title and live web thread URL.
  static Uri buildSmsShareUri({
    required String title,
    required String shareUrl,
  }) {
    final body = 'Live thread on Crime Maps — $title\n$shareUrl';
    return Uri(
      scheme: 'sms',
      queryParameters: <String, String>{'body': body},
    );
  }

  /// Copies [shareUrl] to the system clipboard and shows a brief snackbar.
  static Future<void> copyLiveLink(
    BuildContext context, {
    required String shareUrl,
  }) async {
    await Clipboard.setData(ClipboardData(text: shareUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text('Copied Live Pin link: $shareUrl'),
      ),
    );
  }

  /// Opens the native SMS composer prefilled with the live thread URL, falling
  /// back to copying the URL if SMS is unavailable (e.g. desktop/web).
  static Future<void> shareViaSms(
    BuildContext context, {
    required String title,
    required String shareUrl,
  }) async {
    final uri = buildSmsShareUri(title: title, shareUrl: shareUrl);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      await copyLiveLink(context, shareUrl: shareUrl);
    }
  }
}

/// Modal bottom sheet allowing a signed-in user to publish a shareable Live Pin
/// (`https://crimemaps-515702.web.app/pin/<id>`) with an opening comment, copy
/// the link, or send it via SMS so recipients see the live-updating web thread.
class LivePinShareSheet extends ConsumerStatefulWidget {
  const LivePinShareSheet({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.title,
    required this.subtitle,
    required this.cityKey,
    required this.lat,
    required this.lng,
    this.previewImageUrl,
  });

  final LivePinTargetType targetType;
  final String targetId;
  final String title;
  final String subtitle;
  final String cityKey;
  final double lat;
  final double lng;
  final String? previewImageUrl;

  static Future<LivePin?> show(
    BuildContext context, {
    required LivePinTargetType targetType,
    required String targetId,
    required String title,
    required String subtitle,
    required String cityKey,
    required double lat,
    required double lng,
    String? previewImageUrl,
  }) {
    return showModalBottomSheet<LivePin>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) {
        return LivePinShareSheet(
          targetType: targetType,
          targetId: targetId,
          title: title,
          subtitle: subtitle,
          cityKey: cityKey,
          lat: lat,
          lng: lng,
          previewImageUrl: previewImageUrl,
        );
      },
    );
  }

  @override
  ConsumerState<LivePinShareSheet> createState() => _LivePinShareSheetState();
}

class _LivePinShareSheetState extends ConsumerState<LivePinShareSheet> {
  final TextEditingController _commentController = TextEditingController();
  LivePin? _publishedPin;
  bool _isPublishing = false;
  String? _errorMessage;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      await showAuthSheet(context);
      return;
    }

    setState(() {
      _isPublishing = true;
      _errorMessage = null;
    });

    try {
      final created =
          await ref.read(communityActionsProvider.notifier).createLivePin(
                targetType: widget.targetType,
                targetId: widget.targetId,
                title: widget.title,
                subtitle: widget.subtitle,
                cityKey: widget.cityKey,
                lat: widget.lat,
                lng: widget.lng,
                previewImageUrl: widget.previewImageUrl,
                initialComment: _commentController.text.trim(),
              );
      if (!mounted) return;
      setState(() {
        _publishedPin = created;
        _isPublishing = false;
      });
    } on CommunityAuthRequiredException {
      if (mounted) {
        setState(() => _isPublishing = false);
        await showAuthSheet(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPublishing = false;
          _errorMessage = 'Unable to publish Live Pin: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(
      authControllerProvider.select((AuthUiState s) => s.user),
    );
    final published = _publishedPin;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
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
                    color: AppTheme.accentCrimson.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.accentCrimson.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Icon(
                    Icons.sensors_rounded,
                    color: AppTheme.accentCrimson,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Share Live Pin Thread',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Anyone with the link sees realtime comments & updates',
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
            const SizedBox(height: 14),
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
                  Text(
                    widget.targetType.displayLabel.toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (widget.subtitle.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.targetType == LivePinTargetType.incident) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentAmber.withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  ComplianceConstants.presumedInnocentDisclaimer,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (published != null) ...<Widget>[
              Container(
                key: const Key('live_pin_published_card'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.accentEmerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.accentEmerald.withValues(alpha: 0.55),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          color: AppTheme.accentEmerald,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Live Pin Published!',
                          style: TextStyle(
                            color: AppTheme.accentEmerald,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      published.shareUrl,
                      key: const Key('live_pin_share_url_text'),
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Text or share this link — recipients can watch comments roll in live on the web.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const Key('live_pin_copy_link_button'),
                      onPressed: () => unawaited(
                        LivePinShareHelper.copyLiveLink(
                          context,
                          shareUrl: published.shareUrl,
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: const Text('Copy Link'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('live_pin_sms_share_button'),
                      onPressed: () => unawaited(
                        LivePinShareHelper.shareViaSms(
                          context,
                          title: published.title,
                          shareUrl: published.shareUrl,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: AppTheme.borderSubtle),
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
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  final router = GoRouter.maybeOf(context);
                  Navigator.of(context).pop(published);
                  router?.go('/live-pins');
                },
                icon: const Icon(Icons.forum_rounded, size: 16),
                label: const Text('Open Live Pins Community'),
              ),
            ] else if (user == null) ...<Widget>[
              const Text(
                'Sign in to start a Live Pin thread and generate a realtime shareable link.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                key: const Key('live_pin_signin_to_share_button'),
                onPressed: () => unawaited(showAuthSheet(context)),
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Sign In to Share Live Pin'),
              ),
            ] else ...<Widget>[
              if (_errorMessage != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCrimson.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.accentCrimson),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppTheme.accentCrimson,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              TextField(
                key: const Key('live_pin_opening_comment_field'),
                controller: _commentController,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Opening Comment (Optional)',
                  hintText:
                      'Share context, ask neighbors for updates, or shout out this drop...',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                key: const Key('live_pin_publish_button'),
                onPressed: _isPublishing ? null : () => unawaited(_publish()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentCrimson,
                  foregroundColor: Colors.white,
                ),
                icon: _isPublishing
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.sensors_rounded, size: 18),
                label: Text(
                  _isPublishing ? 'Publishing Live Pin...' : 'Publish Live Pin',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
