import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/account_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'workspace_widgets.dart';
import 'home_area_picker.dart';
import '../../l10n/generated/app_localizations.dart';

/// Controllers and session providers survive display-language changes.
class ConnectedAccountScreen extends ConsumerStatefulWidget {
  const ConnectedAccountScreen({this.next, super.key});
  final String? next;
  @override
  ConsumerState<ConnectedAccountScreen> createState() =>
      _ConnectedAccountScreenState();
}

class _ConnectedAccountScreenState
    extends ConsumerState<ConnectedAccountScreen> {
  var _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _password = TextEditingController(),
      _confirmation = TextEditingController();
  bool _register = false, _busy = false;
  final _visible = <String, bool>{};
  String? _notice;
  String? _homeUpazilaId;
  bool? _isBangladeshi;
  String word(String en, String bn) =>
      ref.read(localeProvider)?.languageCode == 'bn' ? bn : en;

  String? _returnRoute() {
    final value = widget.next;
    final uri = value == null ? null : Uri.tryParse(value);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        (![
              '/add',
              '/my-submissions',
              '/submission-status',
              '/profile',
              '/admin',
              '/admin/review-queue',
              '/admin/heritage-records',
              '/super-admin',
              '/super-admin/people',
            ].contains(uri.path) &&
            !(uri.path.startsWith('/admin/review-queue/') &&
                validContributionId(
                  uri.path.substring('/admin/review-queue/'.length),
                )) &&
            !(RegExp(
                  r'^/admin/heritage-records/[0-9a-fA-F-]{36}(/edit)?$',
                ).hasMatch(uri.path) &&
                validContributionId(uri.path.split('/')[3])))) {
      return null;
    }
    return uri.toString();
  }

  @override
  void dispose() {
    for (final field in [_name, _email, _password, _confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  void _setMode(int index) {
    if (_busy || _register == (index == 1)) return;
    setState(() {
      _register = index == 1;
      _notice = null;
      _visible.clear();
      _password.clear();
      _confirmation.clear();
      _form = GlobalKey<FormState>();
    });
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final repository = ref.read(accountRepositoryProvider)!;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      if (_register) {
        await repository.register(
          _name.text,
          _email.text,
          _password.text,
          homeUpazilaId: _isBangladeshi == true ? _homeUpazilaId : null,
        );
      } else {
        await repository.signIn(_email.text, _password.text);
      }
      if (!mounted) return;
      ref.invalidate(accountIdentityProvider);
      setState(() => _notice = _register ? 'confirmation' : 'success');
    } on Object {
      if (mounted) setState(() => _notice = 'error');
    } finally {
      if (mounted) {
        _password.clear();
        _confirmation.clear();
        _visible.clear();
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(accountRepositoryProvider)!.signOut();
      ref.invalidate(accountIdentityProvider);
    } on Object {
      if (mounted) setState(() => _notice = 'error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    String id,
    String label,
    TextEditingController controller, {
    String? hint,
    bool password = false,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HeritageText(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.667,
          color: Color(0xFF344039),
        ),
      ),
      const SizedBox(height: 6),
      Semantics(
        label: localize(context, label),
        child: TextFormField(
          key: Key('connected-$id'),
          controller: controller,
          enabled: !_busy,
          style: const TextStyle(fontSize: 16, height: 1.25),
          keyboardType: id == 'email'
              ? TextInputType.emailAddress
              : TextInputType.text,
          autofillHints: [
            id == 'email'
                ? AutofillHints.email
                : id == 'name'
                ? AutofillHints.name
                : _register
                ? AutofillHints.newPassword
                : AutofillHints.password,
          ],
          obscureText: password && !(_visible[id] ?? false),
          autocorrect: false,
          enableSuggestions: !password,
          decoration: InputDecoration(
            hintText: hint == null ? null : localize(context, hint),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            filled: true,
            fillColor: const Color(0xFFF0F3F8),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E5E1)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: context.heritage.terracotta,
                width: 2,
              ),
            ),
            suffixIcon: password
                ? IconButton(
                    tooltip: localize(
                      context,
                      (_visible[id] ?? false)
                          ? 'Hide password'
                          : 'Show password',
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: _busy
                        ? null
                        : () => setState(
                            () => _visible[id] = !(_visible[id] ?? false),
                          ),
                    icon: ReferenceIcon(
                      (_visible[id] ?? false) ? 'eye-off' : 'eye',
                      size: 20,
                      color: const Color(0xFF667069),
                    ),
                  )
                : null,
          ),
          validator: validator,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    ref.watch(localeProvider);
    final identity = ref.watch(accountIdentityProvider);
    final account = identity.asData?.value;
    return CitizenScaffold(
      title: 'Account Access',
      backPath: '/profile',
      maxWidth: 520,
      children: [
        const WorkspaceHero(
          title: 'Account Access',
          bangla: 'অ্যাকাউন্টে প্রবেশ',
          eyebrow: 'Sylhet pilot account',
          description: 'Sign in or create your citizen account.',
        ),
        const WorkspaceNotice(
          'Secure account access',
          'Signing in does not upload local drafts, sync saved heritage, or grant administrative access.',
        ),
        if (account != null)
          WorkspaceCard(
            title: 'Signed in',
            center: true,
            leading: const WorkspaceEmblem('user'),
            children: [
              Text(
                account.email,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                word('Account role: ', 'অ্যাকাউন্টের ভূমিকা: ') + account.role,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (_returnRoute() != null)
                WorkspaceButton(
                  'Continue',
                  primary: true,
                  onPressed: () => context.go(_returnRoute()!),
                ),
              WorkspaceButton(
                'Sign Out',
                icon: 'user',
                onPressed: _busy ? null : _signOut,
              ),
              const SizedBox(height: 8),
              WorkspaceButton(
                'Back to User Profile',
                icon: 'arrow-left',
                onPressed: () => context.go('/profile'),
              ),
            ],
          )
        else ...[
          WorkspaceTabs(
            labels: const ['Sign In', 'Register'],
            selected: _register ? 1 : 0,
            icons: const ['arrow-right', 'user'],
            onSelect: _setMode,
          ),
          WorkspaceCard(
            title: _register ? 'Create Account' : 'Sign In',
            description: 'Enter your account details to continue.',
            children: [
              Form(
                key: _form,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_register) ...[
                        _field(
                          'name',
                          'Full Name',
                          _name,
                          hint: 'Your full name',
                          validator: (v) => v == null || v.trim().isEmpty
                              ? word(
                                  'Please enter your full name.',
                                  'আপনার পূর্ণ নাম লিখুন।',
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                      ],
                      _field(
                        'email',
                        'Email Address',
                        _email,
                        hint: 'name@example.com',
                        validator: (v) =>
                            v == null ||
                                !RegExp(
                                  r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                ).hasMatch(v.trim())
                            ? word(
                                'Please enter a valid email address.',
                                'সঠিক ইমেইল ঠিকানা লিখুন।',
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _field(
                        'password',
                        'Password',
                        _password,
                        hint: 'Your password',
                        password: true,
                        validator: (v) =>
                            v == null ||
                                v.isEmpty ||
                                (_register && v.length < 8)
                            ? word(
                                _register
                                    ? 'Use at least 8 characters for your new password.'
                                    : 'Please enter a password.',
                                _register
                                    ? 'নতুন পাসওয়ার্ডে অন্তত ৮টি অক্ষর ব্যবহার করুন।'
                                    : 'পাসওয়ার্ড লিখুন।',
                              )
                            : null,
                      ),
                      if (_register) ...[
                        const SizedBox(height: 16),
                        _field(
                          'confirmation',
                          'Confirm Password',
                          _confirmation,
                          hint: 'Your password',
                          password: true,
                          validator: (v) =>
                              v == null || v.isEmpty || v != _password.text
                              ? word(
                                  'Passwords do not match.',
                                  'পাসওয়ার্ড মেলেনি।',
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<bool>(
                          key: const Key('registration-nationality'),
                          initialValue: _isBangladeshi,
                          isExpanded: true,
                          isDense: false,
                          itemHeight: null,
                          decoration: InputDecoration(
                            labelText: localize(
                              context,
                              'Are you Bangladeshi?',
                            ),
                          ),
                          items: [
                            for (final value in [true, false])
                              DropdownMenuItem(
                                value: value,
                                child: HeritageText(value ? 'Yes' : 'No'),
                              ),
                          ],
                          validator: (value) => value == null
                              ? localize(context, 'Select Yes or No.')
                              : null,
                          onChanged: _busy
                              ? null
                              : (value) => setState(() {
                                  _isBangladeshi = value;
                                  _homeUpazilaId = null;
                                }),
                        ),
                        if (_isBangladeshi == true) ...[
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context).homeUpazila,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          HomeAreaPicker(
                            value: _homeUpazilaId,
                            enabled: !_busy,
                            onChanged: (value) =>
                                setState(() => _homeUpazilaId = value),
                          ),
                        ],
                      ],
                      const SizedBox(height: 20),
                      WorkspaceButton(
                        _busy
                            ? 'Please wait…'
                            : _register
                            ? 'Create Account'
                            : 'Sign In',
                        buttonKey: const Key('connected-auth-submit'),
                        primary: true,
                        icon: _register ? 'user' : 'arrow-right',
                        onPressed: _busy ? null : _submit,
                      ),
                      const SizedBox(height: 12),
                      WorkspaceCopy(
                        _register
                            ? 'Email confirmation is required before signing in.'
                            : 'Your password is never saved in browser storage.',
                        center: true,
                      ),
                      const SizedBox(height: 16),
                      WorkspaceButton(
                        'Back to User Profile',
                        icon: 'arrow-left',
                        onPressed: () => context.go('/profile'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
        if (identity.hasError || _notice == 'error') ...[
          Semantics(
            liveRegion: true,
            child: WorkspaceNotice(
              word(
                'Account access could not be confirmed.',
                'অ্যাকাউন্টে প্রবেশ নিশ্চিত করা যায়নি।',
              ),
              word(
                'Check your details and connection, then try again.',
                'তথ্য ও সংযোগ যাচাই করে আবার চেষ্টা করুন।',
              ),
              warning: true,
            ),
          ),
          if (identity.hasError)
            WorkspaceButton('Sign Out', onPressed: _busy ? null : _signOut),
        ],
        if (_notice == 'confirmation')
          Semantics(
            liveRegion: true,
            child: WorkspaceNotice(
              'Check your email',
              word(
                'Check your email to confirm your account before signing in.',
                'সাইন ইন করার আগে ইমেইল থেকে অ্যাকাউন্ট নিশ্চিত করুন।',
              ),
            ),
          ),
      ],
    );
  }
}

class ConnectedProfileAccount extends ConsumerStatefulWidget {
  const ConnectedProfileAccount({super.key});
  @override
  ConsumerState<ConnectedProfileAccount> createState() =>
      _ConnectedProfileAccountState();
}

class _ConnectedProfileAccountState
    extends ConsumerState<ConnectedProfileAccount> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountIdentityProvider);
    final account = state.asData?.value;
    return WorkspaceCard(
      title: state.isLoading
          ? 'Checking account connection…'
          : state.hasError
          ? 'Account access unavailable'
          : account == null
          ? 'Not signed in'
          : 'Signed in',
      center: true,
      leading: const WorkspaceEmblem('user'),
      description: account == null
          ? 'Browse heritage and keep local drafts without signing in, or connect your citizen account.'
          : null,
      children: [
        if (account != null) ...[
          Text(
            account.email,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
        ],
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 384),
          child: WorkspaceButton(
            account == null
                ? 'Sign In / Register'
                : _busy
                ? 'Please wait…'
                : 'Sign Out',
            icon: 'user',
            onPressed: _busy
                ? null
                : () async {
                    if (account == null) {
                      context.push('/auth');
                      return;
                    }
                    setState(() => _busy = true);
                    try {
                      await ref.read(accountRepositoryProvider)!.signOut();
                      ref.invalidate(accountIdentityProvider);
                    } on Object {
                      if (context.mounted) {
                        showAppMessage(
                          context,
                          'Account access could not be confirmed.',
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
          ),
        ),
        const SizedBox(height: 8),
        const WorkspaceCopy(
          'Account access does not upload drafts or grant administrative permissions.',
          center: true,
        ),
      ],
    );
  }
}
