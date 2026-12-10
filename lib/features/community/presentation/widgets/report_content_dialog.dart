import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/community_models.dart';
import '../community_controller.dart';

/// Dark car-nav Apple Guideline 1.2 UGC reporting dialog for flagging Live Pins
/// or community comments for moderation review.
///
/// Works for both guests and signed-in users without collecting private email
/// or phone contact fields.
class ReportContentDialog extends ConsumerStatefulWidget {
  const ReportContentDialog({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.targetLabel,
    this.reportedAuthorUid,
    this.reportedAuthorName,
  });

  /// Must be `'live_pin'` or `'comment'`.
  final String targetType;
  final String targetId;
  final String targetLabel;
  final String? reportedAuthorUid;
  final String? reportedAuthorName;

  /// Opens [ReportContentDialog] and returns `true` when a report is submitted.
  static Future<bool?> show(
    BuildContext context, {
    required String targetType,
    required String targetId,
    required String targetLabel,
    String? reportedAuthorUid,
    String? reportedAuthorName,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return ReportContentDialog(
          targetType: targetType,
          targetId: targetId,
          targetLabel: targetLabel,
          reportedAuthorUid: reportedAuthorUid,
          reportedAuthorName: reportedAuthorName,
        );
      },
    );
  }

  /// Displays a crisp dark car-nav confirmation dialog before blocking a user.
  static Future<bool> confirmBlockUser(
    BuildContext context, {
    required String displayName,
  }) async {
    final safeName =
        displayName.trim().isEmpty ? 'this user' : displayName.trim();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppTheme.borderSubtle),
          ),
          title: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentCrimson.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.block_rounded,
                  color: AppTheme.accentCrimson,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Block $safeName?',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'All Live Pins and comments from $safeName will be hidden immediately across Crime Maps. You can unblock them anytime from Live Pins.',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            ElevatedButton(
              key: const Key('confirm_block_user_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCrimson,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('Block User'),
            ),
          ],
        );
      },
    );
    return confirmed == true;
  }

  @override
  ConsumerState<ReportContentDialog> createState() =>
      _ReportContentDialogState();
}

class _ReportContentDialogState extends ConsumerState<ReportContentDialog> {
  final TextEditingController _detailsController = TextEditingController();
  ContentReportReason? _selectedReason;
  bool _isSubmitting = false;
  bool _submitted = false;
  String? _errorText;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  String get _dialogTitle =>
      widget.targetType == 'live_pin' ? 'Report Live Pin' : 'Report Comment';

  Future<void> _submit() async {
    final reason = _selectedReason;
    if (reason == null) {
      setState(() {
        _errorText = 'Please select a reason for this report.';
      });
      return;
    }
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      await ref.read(communityActionsProvider.notifier).reportContent(
            targetType: widget.targetType,
            targetId: widget.targetId,
            reason: reason,
            details: _detailsController.text.trim(),
            reportedAuthorUid: widget.reportedAuthorUid,
          );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitted = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = 'Could not submit report: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('report_content_dialog'),
      backgroundColor: AppTheme.surfaceDark,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderSubtle),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _submitted ? _buildConfirmationView() : _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildConfirmationView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.accentEmerald.withValues(alpha: 0.55),
              ),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.accentEmerald,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Report submitted for moderation review',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Thank you for helping keep Crime Maps safe. Our moderation team reviews flagged content promptly. You can also block this user from the menu to hide all of their posts immediately.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          key: const Key('report_content_done_button'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Done'),
        ),
      ],
    );
  }

  Widget _buildFormView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppTheme.accentCrimson.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentCrimson.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                Icons.flag_rounded,
                color: AppTheme.accentCrimson,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _dialogTitle,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.targetLabel,
                    maxLines: 2,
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
              onPressed:
                  _isSubmitting ? null : () => Navigator.of(context).pop(false),
              icon: const Icon(
                Icons.close_rounded,
                color: AppTheme.textSecondary,
                size: 20,
              ),
              visualDensity: VisualDensity.compact,
              tooltip: 'Close',
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'Select a moderation reason',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (final reason in ContentReportReason.values) ...<Widget>[
          _ReasonOptionTile(
            reason: reason,
            selected: _selectedReason == reason,
            onTap: _isSubmitting
                ? null
                : () {
                    setState(() {
                      _selectedReason = reason;
                      _errorText = null;
                    });
                  },
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 6),
        TextField(
          key: const Key('report_content_details_field'),
          controller: _detailsController,
          enabled: !_isSubmitting,
          minLines: 2,
          maxLines: 4,
          maxLength: 500,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 13,
          ),
          decoration: const InputDecoration(
            labelText: 'Additional details (optional)',
            hintText: 'Share context for our moderation team (max 500 chars)',
          ),
        ),
        if (_errorText != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _errorText!,
            style: const TextStyle(
              color: AppTheme.accentCrimson,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: _isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textSecondary,
                  side: const BorderSide(color: AppTheme.borderSubtle),
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                key: const Key('report_content_submit_button'),
                onPressed:
                    _isSubmitting ? null : () => unawaited(_submit()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentCrimson,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 16),
                label: Text(_isSubmitting ? 'Submitting...' : 'Submit Report'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReasonOptionTile extends StatelessWidget {
  const _ReasonOptionTile({
    required this.reason,
    required this.selected,
    required this.onTap,
  });

  final ContentReportReason reason;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey<String>('report-reason-${reason.wireValue}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.accentCrimson.withValues(alpha: 0.14)
              : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppTheme.accentCrimson.withValues(alpha: 0.75)
                : AppTheme.borderSubtle,
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 18,
              color: selected ? AppTheme.accentCrimson : AppTheme.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    reason.displayLabel,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    reason.description,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
