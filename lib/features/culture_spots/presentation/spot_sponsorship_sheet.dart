import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../data/spot_sponsorship_repository.dart';
import '../domain/culture_spot_model.dart';
import '../domain/spot_sponsorship_lead.dart';

/// Presents the dark car-nav glassmorphic B2B "Claim / Sponsor This Culture
/// Spot" inquiry modal sheet.
///
/// Returns `true` when the user completes a sponsorship inquiry and dismisses
/// the confirmation card, or `null`/`false` if dismissed without submitting.
Future<bool?> showSpotSponsorshipSheet(
  BuildContext context, {
  required CultureSpot spot,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      return SpotSponsorshipSheet(spot: spot);
    },
  );
}

/// Dark car-nav glassmorphic bottom sheet for capturing direct B2B local
/// business sponsorship leads on a Hip-Hop [CultureSpot].
class SpotSponsorshipSheet extends ConsumerStatefulWidget {
  const SpotSponsorshipSheet({
    super.key,
    required this.spot,
  });

  final CultureSpot spot;

  @override
  ConsumerState<SpotSponsorshipSheet> createState() =>
      _SpotSponsorshipSheetState();
}

class _SpotSponsorshipSheetState extends ConsumerState<SpotSponsorshipSheet> {
  static const Color _goldBright = Color(0xFFFDE68A);
  static const Color _amber = Color(0xFFF59E0B);

  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _contactEmailController = TextEditingController();
  final TextEditingController _contactPhoneController = TextEditingController();
  final TextEditingController _promoNoteController = TextEditingController();

  SponsorshipTier _selectedTier = SponsorshipTier.featuredPin99;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _referenceId;
  String _submittedBusinessName = '';

  @override
  void dispose() {
    _businessNameController.dispose();
    _contactNameController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _promoNoteController.dispose();
    super.dispose();
  }

  static IconData _categoryIcon(CultureSpotCategory category) =>
      switch (category) {
        CultureSpotCategory.studio => Icons.mic_rounded,
        CultureSpotCategory.label => Icons.album_rounded,
        CultureSpotCategory.mediaRadioPodcast => Icons.podcasts_rounded,
        CultureSpotCategory.venueClub => Icons.nightlife_rounded,
        CultureSpotCategory.streetwear => Icons.checkroom_rounded,
      };

  Future<void> _submitLead() async {
    final lead = SpotSponsorshipLead(
      id: '',
      spotId: widget.spot.id,
      spotName: widget.spot.name,
      spotCategory: widget.spot.category.wireValue,
      citySlug: widget.spot.citySlug,
      cityName: widget.spot.cityName,
      businessName: _businessNameController.text.trim(),
      contactName: _contactNameController.text.trim(),
      contactEmail: _contactEmailController.text.trim(),
      contactPhone: _contactPhoneController.text.trim(),
      tier: _selectedTier,
      promoNote: _promoNoteController.text.trim(),
      status: SpotSponsorshipLead.defaultStatus,
      createdAtIso: DateTime.now().toUtc().toIso8601String(),
    );

    final validationError = lead.validate();
    if (validationError != null) {
      setState(() => _errorMessage = validationError);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final refId = await ref
          .read(spotSponsorshipRepositoryProvider)
          .submitLead(lead);
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _referenceId = refId;
        _submittedBusinessName = lead.businessName;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Could not submit inquiry right now. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final spot = widget.spot;
    final categoryAccent = Color(spot.category.accentArgb);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            key: const ValueKey<String>('spot-sponsorship-sheet'),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xF5131C2E), Color(0xFA0B0F17)],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(
                top: BorderSide(
                  color: _amber.withValues(alpha: 0.55),
                  width: 1.4,
                ),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 24),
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
                  const SizedBox(height: 14),

                  // Spot header card
                  _buildSpotHeader(context, spot, categoryAccent),
                  const SizedBox(height: 16),

                  if (_referenceId != null)
                    _buildConfirmationView(context, _referenceId!)
                  else
                    _buildInquiryForm(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpotHeader(
    BuildContext context,
    CultureSpot spot,
    Color categoryAccent,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            _amber.withValues(alpha: 0.16),
            const Color(0xFF121A2B),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _amber.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: categoryAccent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: categoryAccent),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          _categoryIcon(spot.category),
                          size: 13,
                          color: categoryAccent,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            spot.category.displayLabel.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: categoryAccent,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _amber.withValues(alpha: 0.7)),
                ),
                child: const Text(
                  'B2B PARTNER',
                  style: TextStyle(
                    color: _goldBright,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: const ValueKey<String>('spot-sponsorship-close-btn'),
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(_referenceId != null),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            spot.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            spot.locationSubtitle,
            style: const TextStyle(
              color: _goldBright,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (spot.address.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              spot.address,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInquiryForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          'SELECT SPONSORSHIP PACKAGE',
          style: TextStyle(
            color: _goldBright,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        for (final tier in SponsorshipTier.values) ...<Widget>[
          _buildTierCard(tier),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        const Text(
          'BUSINESS & CONTACT DETAILS',
          style: TextStyle(
            color: AppTheme.accentCyan,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey<String>('sponsorship-business-name-field'),
          controller: _businessNameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Business / Venue / Brand Name',
            hintText: 'e.g. ${widget.spot.name}',
            prefixIcon: const Icon(Icons.storefront_rounded, size: 19),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey<String>('sponsorship-contact-name-field'),
          controller: _contactNameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Your Name',
            hintText: 'Owner, manager, or marketing lead',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey<String>('sponsorship-contact-email-field'),
          controller: _contactEmailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Business Email',
            hintText: 'partnerships@yourbrand.com',
            prefixIcon: Icon(Icons.email_outlined, size: 19),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey<String>('sponsorship-contact-phone-field'),
          controller: _contactPhoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone (Optional)',
            hintText: '(404) 555-0199',
            prefixIcon: Icon(Icons.phone_outlined, size: 19),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey<String>('sponsorship-promo-note-field'),
          controller: _promoNoteController,
          minLines: 2,
          maxLines: 3,
          maxLength: 300,
          decoration: const InputDecoration(
            labelText: 'Promo / Drop Details (Optional)',
            hintText:
                'Booking link, studio deal, upcoming show, or capsule drop...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 10),

        // Direct B2B disclosure (clean B2B lead capture, zero consumer IAP)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1726),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.verified_outlined,
                color: _amber,
                size: 18,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Direct B2B local business sponsorship inquiry — our '
                  'partnerships team contacts you within 24 hours to verify '
                  'ownership & activate your featured spot.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: 12),
          Container(
            key: const ValueKey<String>('spot-sponsorship-error'),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTheme.accentCrimson.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.accentCrimson),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.accentCrimson,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFFCA5A5),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),

        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[_goldBright, _amber],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: _amber.withValues(alpha: 0.30),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            key: const ValueKey<String>('spot-sponsorship-submit-btn'),
            onPressed: _isSubmitting ? null : () => unawaited(_submitLead()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              foregroundColor: AppTheme.bgDark,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppTheme.bgDark,
                    ),
                  )
                : const Icon(Icons.campaign_rounded, size: 20),
            label: Text(
              _isSubmitting
                  ? 'Sending Partnership Inquiry...'
                  : 'Request ${_selectedTier.label} (${_selectedTier.priceMonthlyLabel})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTierCard(SponsorshipTier tier) {
    final isSelected = _selectedTier == tier;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('sponsorship-tier-${tier.wireValue}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _selectedTier = tier),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? _amber.withValues(alpha: 0.14)
                : AppTheme.surfaceElevated.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? _amber : AppTheme.borderSubtle,
              width: isSelected ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: isSelected ? _amber : AppTheme.textSecondary,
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
                            '${tier.priceMonthlyLabel} ${tier.label}',
                            style: TextStyle(
                              color: isSelected
                                  ? _goldBright
                                  : AppTheme.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tier.tagline,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmationView(BuildContext context, String referenceId) {
    return Container(
      key: const ValueKey<String>('spot-sponsorship-confirmation'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentEmerald.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.accentEmerald.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(
                Icons.check_circle_rounded,
                color: AppTheme.accentEmerald,
                size: 24,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sponsorship Inquiry Received!',
                  style: TextStyle(
                    color: AppTheme.accentEmerald,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Thanks, $_submittedBusinessName — our partnerships team received '
            'your ${_selectedTier.label} (${_selectedTier.priceMonthlyLabel}) '
            'request for ${widget.spot.name} and will contact you within 24 hours.',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.bgDark.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Row(
              children: <Widget>[
                const Text(
                  'REF ID:',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SelectableText(
                    referenceId,
                    key: const ValueKey<String>('spot-sponsorship-ref-id'),
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy Reference ID',
                  onPressed: () {
                    unawaited(Clipboard.setData(ClipboardData(text: referenceId)));
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(
                        content: Text('Copied reference ID: $referenceId'),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 17,
                    color: AppTheme.accentCyan,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            key: const ValueKey<String>('spot-sponsorship-done-btn'),
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentEmerald,
              foregroundColor: AppTheme.bgDark,
              minimumSize: const Size(double.infinity, 46),
            ),
            child: const Text(
              'Done',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
