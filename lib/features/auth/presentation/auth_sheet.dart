import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/compliance_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/auth_user.dart';
import 'auth_controller.dart';

/// Opens the Crime Maps Sign-In / Create Account / Profile bottom sheet.
///
/// When [requirePublisherContact] is true (e.g. from the Creator Portal
/// "Sign In to Publish" flow), both email and phone number are required before
/// the sheet dismisses.
Future<void> showAuthSheet(
  BuildContext context, {
  bool requirePublisherContact = false,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return AuthSheet(requirePublisherContact: requirePublisherContact);
    },
  );
}

/// Compact reusable account pill button for AppBars (Creator, Pro, Radar).
class AccountActionChip extends ConsumerWidget {
  const AccountActionChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(
      authControllerProvider.select((AuthUiState s) => s.user),
    );

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ActionChip(
        key: const Key('account_action_chip'),
        avatar: Icon(
          user == null ? Icons.login_rounded : Icons.verified_user_rounded,
          size: 16,
          color: user == null ? AppTheme.accentCyan : AppTheme.accentEmerald,
        ),
        label: Text(
          user == null ? 'Sign In' : user.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        backgroundColor: AppTheme.surfaceElevated,
        side: BorderSide(
          color: user == null ? AppTheme.borderSubtle : AppTheme.accentEmerald,
        ),
        onPressed: () => unawaited(showAuthSheet(context)),
      ),
    );
  }
}

/// Interactive Sign-In / Create Account / Profile modal sheet.
class AuthSheet extends ConsumerStatefulWidget {
  const AuthSheet({
    super.key,
    this.requirePublisherContact = false,
  });

  final bool requirePublisherContact;

  @override
  ConsumerState<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends ConsumerState<AuthSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isSignUpMode = false;
  bool _isArtistAccount = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _popIfPossible() {
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitEmailAuth() async {
    final notifier = ref.read(authControllerProvider.notifier);
    final bool ok;
    if (_isSignUpMode) {
      ok = await notifier.signUpWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
        displayName: _nameController.text,
        isArtist: _isArtistAccount,
        phoneNumber: _phoneController.text,
        requirePhoneNumber: widget.requirePublisherContact,
      );
    } else {
      ok = await notifier.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
        phoneNumber: _phoneController.text,
        requirePhoneNumber: widget.requirePublisherContact,
      );
    }
    if (!ok || !mounted) return;
    final AppUser? signedInUser = ref.read(authControllerProvider).user;
    if (!widget.requirePublisherContact ||
        (signedInUser != null && signedInUser.hasPublisherContact)) {
      _popIfPossible();
    }
  }

  Future<void> _submitProvider(AuthProviderType provider) async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signInWithProvider(provider);
    if (!ok || !mounted) return;
    final AppUser? signedInUser = ref.read(authControllerProvider).user;
    if (widget.requirePublisherContact &&
        (signedInUser == null || !signedInUser.hasPublisherContact)) {
      // Stay open so _SignedInProfileView collects the required email & phone.
      return;
    }
    _popIfPossible();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: user != null
            ? _SignedInProfileView(
                user: user,
                isLoading: authState.isLoading,
                errorMessage: authState.errorMessage,
                infoMessage: authState.infoMessage,
                requirePublisherContact: widget.requirePublisherContact,
                onSavePublisherContact: (String email, String phone) async {
                  final saved = await ref
                      .read(authControllerProvider.notifier)
                      .updatePublisherContact(
                        email: email,
                        phoneNumber: phone,
                      );
                  if (saved && widget.requirePublisherContact && mounted) {
                    _popIfPossible();
                  }
                  return saved;
                },
                onSignOut: () async {
                  await ref.read(authControllerProvider.notifier).signOut();
                  _popIfPossible();
                },
                onDeleteAccount: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext dialogContext) {
                      return AlertDialog(
                        backgroundColor: AppTheme.surfaceDark,
                        title: const Text('Delete Account?'),
                        content: const Text(
                          'This permanently deletes your Crime Maps account and saved profile settings. This action cannot be undone.',
                        ),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            key: const Key('auth_confirm_delete_button'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentCrimson,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            child: const Text('Delete Permanently'),
                          ),
                        ],
                      );
                    },
                  );
                  if (confirmed != true) return;
                  final deleted = await ref
                      .read(authControllerProvider.notifier)
                      .deleteAccount();
                  if (deleted && mounted) {
                    _popIfPossible();
                  }
                },
              )
            : Column(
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
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.shield_outlined,
                        color: AppTheme.accentCyan,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.requirePublisherContact
                              ? 'Sign In to Publish'
                              : (_isSignUpMode
                                  ? 'Create Crime Maps Account'
                                  : 'Sign In to Crime Maps'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.requirePublisherContact
                        ? 'Both your email address and phone number are required to publish audio to Indie Stream/Podcast. Your phone number is kept private on your account for creator verification and is never shown publicly.'
                        : 'Browsing the crime map and submitting 100% free record removal requests never require an account. Sign in to upload indie tracks, submit civic camera/territory updates, or sync Pro geofences.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (authState.errorMessage != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentCrimson.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.accentCrimson),
                      ),
                      child: Text(
                        authState.errorMessage!,
                        style: const TextStyle(
                          color: AppTheme.accentCrimson,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (authState.infoMessage != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.accentEmerald),
                      ),
                      child: Text(
                        authState.infoMessage!,
                        style: const TextStyle(
                          color: AppTheme.accentEmerald,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_isSignUpMode) ...<Widget>[
                    TextField(
                      key: const Key('auth_name_field'),
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Display Name / Artist Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    key: const Key('auth_email_field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  if (widget.requirePublisherContact ||
                      _isSignUpMode) ...<Widget>[
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('auth_phone_field'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: widget.requirePublisherContact
                            ? 'Phone Number (Required to Publish)'
                            : 'Phone Number (Optional)',
                        hintText: '(405) 555-0199',
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('auth_password_field'),
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password (min 6 chars)',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  if (_isSignUpMode) ...<Widget>[
                    const SizedBox(height: 6),
                    CheckboxListTile(
                      key: const Key('auth_artist_checkbox'),
                      contentPadding: EdgeInsets.zero,
                      value: _isArtistAccount,
                      onChanged: (bool? v) {
                        setState(() => _isArtistAccount = v ?? false);
                      },
                      title: const Text(
                        'Register as an Independent Music Artist',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  ElevatedButton(
                    key: const Key('auth_submit_button'),
                    onPressed: authState.isLoading
                        ? null
                        : () => unawaited(_submitEmailAuth()),
                    child: authState.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isSignUpMode ? 'Create Account' : 'Sign In'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('auth_google_button'),
                          onPressed: authState.isLoading
                              ? null
                              : () => unawaited(
                                    _submitProvider(AuthProviderType.google),
                                  ),
                          icon: const Icon(Icons.g_mobiledata_rounded),
                          label: const Text('Google'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('auth_apple_button'),
                          onPressed: authState.isLoading
                              ? null
                              : () => unawaited(
                                    _submitProvider(AuthProviderType.apple),
                                  ),
                          icon: const Icon(Icons.apple_rounded),
                          label: const Text('Apple'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      TextButton(
                        key: const Key('auth_toggle_mode_button'),
                        onPressed: () {
                          setState(() => _isSignUpMode = !_isSignUpMode);
                        },
                        child: Text(
                          _isSignUpMode
                              ? 'Already have an account? Sign In'
                              : 'Need an account? Sign Up',
                        ),
                      ),
                      if (!_isSignUpMode)
                        TextButton(
                          onPressed: () {
                            unawaited(
                              ref
                                  .read(authControllerProvider.notifier)
                                  .sendPasswordReset(_emailController.text),
                            );
                          },
                          child: const Text('Reset Password'),
                        ),
                    ],
                  ),
                  const Divider(height: 20),
                  const _LegalLinksRow(),
                ],
              ),
      ),
    );
  }
}

class _LegalLinksRow extends StatelessWidget {
  const _LegalLinksRow();

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      children: <Widget>[
        TextButton(
          onPressed: () =>
              unawaited(_openUrl(ComplianceConstants.privacyPolicyUrl)),
          child: const Text('Privacy Policy', style: TextStyle(fontSize: 12)),
        ),
        TextButton(
          onPressed: () =>
              unawaited(_openUrl(ComplianceConstants.termsOfServiceUrl)),
          child: const Text('Terms & DMCA', style: TextStyle(fontSize: 12)),
        ),
        TextButton(
          onPressed: () =>
              unawaited(_openUrl(ComplianceConstants.freeRemovalPortalUrl)),
          child: const Text(
            'Free Record Removal',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _SignedInProfileView extends StatefulWidget {
  const _SignedInProfileView({
    required this.user,
    required this.isLoading,
    required this.requirePublisherContact,
    required this.onSavePublisherContact,
    required this.onSignOut,
    required this.onDeleteAccount,
    this.errorMessage,
    this.infoMessage,
  });

  final AppUser user;
  final bool isLoading;
  final bool requirePublisherContact;
  final String? errorMessage;
  final String? infoMessage;
  final Future<bool> Function(String email, String phoneNumber)
      onSavePublisherContact;
  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;

  @override
  State<_SignedInProfileView> createState() => _SignedInProfileViewState();
}

class _SignedInProfileViewState extends State<_SignedInProfileView> {
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _isEditingContact = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(
      text: widget.user.phoneNumber ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _SignedInProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _emailController.text = widget.user.email;
      _phoneController.text = widget.user.phoneNumber ?? '';
      _isEditingContact = false;
    } else if (_phoneController.text.isEmpty &&
        (widget.user.phoneNumber?.isNotEmpty ?? false)) {
      _phoneController.text = widget.user.phoneNumber!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitContact() async {
    final bool saved = await widget.onSavePublisherContact(
      _emailController.text,
      _phoneController.text,
    );
    if (saved && mounted) {
      setState(() => _isEditingContact = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppUser user = widget.user;
    final bool needsPublisherContact =
        widget.requirePublisherContact && !user.hasPublisherContact;
    final bool showContactForm = needsPublisherContact || _isEditingContact;

    return Column(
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
        const SizedBox(height: 16),
        if (widget.errorMessage != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.accentCrimson.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.accentCrimson),
            ),
            child: Text(
              widget.errorMessage!,
              style: const TextStyle(
                color: AppTheme.accentCrimson,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        if (widget.infoMessage != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.accentEmerald),
            ),
            child: Text(
              widget.infoMessage!,
              style: const TextStyle(
                color: AppTheme.accentEmerald,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: AppTheme.accentCyan.withValues(alpha: 0.2),
              child: const Icon(
                Icons.verified_user_rounded,
                color: AppTheme.accentCyan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    user.displayName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.phone_outlined,
                        size: 13,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          user.hasPhoneNumber
                              ? user.phoneNumber!
                              : 'No phone number added',
                          style: TextStyle(
                            fontSize: 12,
                            color: user.hasPhoneNumber
                                ? AppTheme.accentEmerald
                                : AppTheme.accentAmber,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (user.isArtist)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.accentPurple),
                ),
                child: const Text(
                  'INDIE ARTIST',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentPurple,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (showContactForm)
          Container(
            key: const Key('auth_publisher_contact_card'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: (needsPublisherContact
                      ? AppTheme.accentAmber
                      : AppTheme.accentCyan)
                  .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: needsPublisherContact
                    ? AppTheme.accentAmber.withValues(alpha: 0.7)
                    : AppTheme.accentCyan.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.contact_phone_outlined,
                      size: 18,
                      color: needsPublisherContact
                          ? AppTheme.accentAmber
                          : AppTheme.accentCyan,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        needsPublisherContact
                            ? 'Publisher Contact Required (Email & Phone)'
                            : 'Update Publisher Contact (Private)',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: needsPublisherContact
                              ? AppTheme.accentAmber
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Both email and phone number are required to publish audio to Indie Stream/Podcast. Kept private on your account and never shown on public tracks.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('auth_contact_email_field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address (Required to Publish)',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('auth_phone_field'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (Required to Publish)',
                    hintText: '(405) 555-0199',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  key: const Key('auth_save_contact_button'),
                  onPressed: widget.isLoading
                      ? null
                      : () => unawaited(_submitContact()),
                  child: widget.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          needsPublisherContact
                              ? 'Save Contact & Continue'
                              : 'Save Contact',
                        ),
                ),
                if (!needsPublisherContact) ...<Widget>[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: widget.isLoading
                        ? null
                        : () {
                            _emailController.text = user.email;
                            _phoneController.text = user.phoneNumber ?? '';
                            setState(() => _isEditingContact = false);
                          },
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.contact_phone_outlined,
                  size: 18,
                  color: AppTheme.accentCyan,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Publisher Contact (Private)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        user.hasPhoneNumber
                            ? '${user.email} • ${user.phoneNumber}'
                            : 'Add a phone number to publish on Indie Stream/Podcast',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('auth_edit_contact_button'),
                  onPressed: widget.isLoading
                      ? null
                      : () {
                          _emailController.text = user.email;
                          _phoneController.text = user.phoneNumber ?? '';
                          setState(() => _isEditingContact = true);
                        },
                  child: Text(user.hasPhoneNumber ? 'Edit' : 'Add Phone'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('auth_signout_button'),
          onPressed: widget.isLoading ? null : widget.onSignOut,
          icon: const Icon(Icons.logout_rounded, color: AppTheme.accentAmber),
          label: const Text(
            'Sign Out',
            style: TextStyle(color: AppTheme.accentAmber),
          ),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          key: const Key('auth_delete_account_button'),
          onPressed: widget.isLoading ? null : widget.onDeleteAccount,
          icon: const Icon(
            Icons.delete_forever_outlined,
            color: AppTheme.accentCrimson,
            size: 18,
          ),
          label: const Text(
            'Delete Account Permanently',
            style: TextStyle(color: AppTheme.accentCrimson),
          ),
        ),
        const Divider(height: 20),
        const _LegalLinksRow(),
      ],
    );
  }
}
