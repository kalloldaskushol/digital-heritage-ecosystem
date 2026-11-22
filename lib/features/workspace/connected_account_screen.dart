import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/account_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'workspace_widgets.dart';

/// Account values are literal; changing language keeps controllers and session.
class ConnectedAccountScreen extends ConsumerStatefulWidget {
  const ConnectedAccountScreen({super.key});
  @override
  ConsumerState<ConnectedAccountScreen> createState() =>
      _ConnectedAccountScreenState();
}

class _ConnectedAccountScreenState
    extends ConsumerState<ConnectedAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _password = TextEditingController(),
      _confirmation = TextEditingController();
  bool _register = false, _busy = false;
  String? _notice;
  String word(String en, String bn) =>
      ref.watch(localeProvider)?.languageCode == 'bn' ? bn : en;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final repository = ref.read(accountRepositoryProvider)!;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      if (_register) {
        await repository.register(_name.text, _email.text, _password.text);
      } else {
        await repository.signIn(_email.text, _password.text);
      }
      if (!mounted) return;
      _password.clear();
      _confirmation.clear();
      ref.invalidate(accountIdentityProvider);
      setState(() => _notice = _register ? 'confirmation' : 'success');
    } on Object {
      if (mounted) setState(() => _notice = 'error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(accountIdentityProvider);
    return CitizenScaffold(
      title: 'Account Access',
      backPath: '/profile',
      maxWidth: 520,
      children: [
        if (identity.asData?.value case final account?)
          WorkspaceCard(
            title: 'Account Access',
            children: [
              Text(account.email),
              Text(
                word('Account role: ', 'অ্যাকাউন্টের ভূমিকা: ') + account.role,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        try {
                          await ref.read(accountRepositoryProvider)!.signOut();
                          ref.invalidate(accountIdentityProvider);
                        } on Object {
                          if (mounted) setState(() => _notice = 'error');
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                child: Text(word('Sign Out', 'সাইন আউট')),
              ),
            ],
          )
        else
          WorkspaceCard(
            title: _register ? 'Create Account' : 'Sign In',
            children: [
              Form(
                key: _form,
                child: AutofillGroup(
                  child: Column(
                    children: [
                      if (_register)
                        TextFormField(
                          key: const Key('connected-name'),
                          controller: _name,
                          autofillHints: const [AutofillHints.name],
                          decoration: InputDecoration(
                            labelText: word('Full Name', 'পূর্ণ নাম'),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? word('Enter your name.', 'আপনার নাম লিখুন।')
                              : null,
                        ),
                      TextFormField(
                        key: const Key('connected-email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: word('Email Address', 'ইমেইল ঠিকানা'),
                        ),
                        validator: (v) =>
                            v == null ||
                                !RegExp(
                                  r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                ).hasMatch(v.trim())
                            ? word('Enter a valid email.', 'সঠিক ইমেইল লিখুন।')
                            : null,
                      ),
                      TextFormField(
                        key: const Key('connected-password'),
                        controller: _password,
                        obscureText: true,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: [
                          _register
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        decoration: InputDecoration(
                          labelText: word('Password', 'পাসওয়ার্ড'),
                        ),
                        validator: (v) =>
                            v == null ||
                                v.isEmpty ||
                                (_register && v.length < 12)
                            ? word(
                                _register
                                    ? 'Use at least 12 characters.'
                                    : 'Enter your password.',
                                _register
                                    ? 'অন্তত ১২টি অক্ষর ব্যবহার করুন।'
                                    : 'আপনার পাসওয়ার্ড লিখুন।',
                              )
                            : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 20),
                      if (_register) ...[
                        TextFormField(
                          key: const Key('connected-confirmation'),
                          controller: _confirmation,
                          obscureText: true,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            labelText: word(
                              'Confirm Password',
                              'পাসওয়ার্ড নিশ্চিত করুন',
                            ),
                          ),
                          validator: (v) => v != _password.text
                              ? word(
                                  'Passwords do not match.',
                                  'পাসওয়ার্ড মেলেনি।',
                                )
                              : null,
                        ),
                        const SizedBox(height: 20),
                      ],
                      FilledButton(
                        key: const Key('connected-auth-submit'),
                        onPressed: _busy ? null : _submit,
                        child: Text(
                          _busy
                              ? word('Please wait...', 'অপেক্ষা করুন...')
                              : _register
                              ? word('Create Account', 'অ্যাকাউন্ট তৈরি করুন')
                              : word('Sign In', 'সাইন ইন'),
                        ),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _register = !_register;
                                _notice = null;
                                _password.clear();
                                _confirmation.clear();
                              }),
                        child: Text(
                          _register
                              ? word('Sign In', 'সাইন ইন')
                              : word('Register', 'নিবন্ধন'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        if (identity.hasError || _notice == 'error')
          Text(
            word(
              'Account access could not be confirmed. Check your details and connection, then try again.',
              'অ্যাকাউন্টে প্রবেশ নিশ্চিত করা যায়নি। তথ্য ও সংযোগ যাচাই করে আবার চেষ্টা করুন।',
            ),
          ),
        if (identity.hasError)
          TextButton(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    try {
                      await ref.read(accountRepositoryProvider)!.signOut();
                      ref.invalidate(accountIdentityProvider);
                    } on Object {
                      if (mounted) setState(() => _notice = 'error');
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
            child: Text(word('Sign Out', 'সাইন আউট')),
          ),
        if (_notice == 'confirmation')
          Semantics(
            liveRegion: true,
            child: Text(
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

class ConnectedProfileAccount extends ConsumerWidget {
  const ConnectedProfileAccount({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountIdentityProvider);
    final bn = ref.watch(localeProvider)?.languageCode == 'bn';
    return WorkspaceCard(
      title: 'Account Access',
      children: [
        state.when(
          data: (account) => Text(
            account?.email ??
                (bn ? 'সাইন ইন করুন।' : 'Sign in to your account.'),
          ),
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => Text(
            bn
                ? 'অ্যাকাউন্টে প্রবেশ নিশ্চিত করা যায়নি।'
                : 'Account access could not be confirmed.',
          ),
        ),
      ],
    );
  }
}
