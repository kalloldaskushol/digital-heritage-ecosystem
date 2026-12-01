import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/citizen_workspace.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'workspace_widgets.dart';
import 'registration_home_fields.dart';

class AccountAccessScreen extends StatefulWidget {
  const AccountAccessScreen({super.key});
  @override
  State<AccountAccessScreen> createState() => _AccountAccessScreenState();
}

class _AccountAccessScreenState extends State<AccountAccessScreen> {
  final _fields = {
    for (final key in ['name', 'email', 'password', 'confirmation'])
      key: TextEditingController(),
  };
  final _focus = {
    for (final key in ['name', 'email', 'password', 'confirmation'])
      key: FocusNode(),
  };
  final _visible = <String, bool>{};
  Map<String, String> _errors = {};
  bool _register = false, _result = false;
  final _registrationKey = GlobalKey<FormState>();
  bool? _isBangladeshi;
  String? _homeUpazilaId;
  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _mode(int index) {
    setState(() {
      _register = index == 1;
      for (final c in _fields.values) {
        c.clear();
      }
      _errors = {};
      _visible.clear();
      _result = false;
      _isBangladeshi = null;
      _homeUpazilaId = null;
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final errors = validateAccountPreview(
      register: _register,
      name: _fields['name']!.text,
      email: _fields['email']!.text,
      password: _fields['password']!.text,
      confirmation: _fields['confirmation']!.text,
    );
    final registrationValid =
        !_register || _registrationKey.currentState!.validate();
    setState(() {
      _errors = errors;
      _result = errors.isEmpty && registrationValid;
      if (_result) {
        for (final c in _fields.values) {
          c.clear();
        }
        _visible.clear();
      }
    });
    if (errors.isNotEmpty) _focus[errors.keys.first]!.requestFocus();
  }

  @override
  Widget build(BuildContext context) => CitizenScaffold(
    title: 'Account Access',
    backPath: '/profile',
    maxWidth: 520,
    children: [
      const WorkspaceHero(
        title: 'Account Access',
        bangla: 'অ্যাকাউন্টে প্রবেশ',
        eyebrow: 'Prototype preview',
        description: 'Preview the sign-in and registration experience.',
      ),
      const WorkspaceNotice(
        'Authentication not connected',
        'These forms are a prototype preview. They do not sign you in or create an account. Use example details only.',
      ),
      WorkspaceTabs(
        labels: const ['Sign In', 'Register'],
        selected: _register ? 1 : 0,
        onSelect: _mode,
      ),
      WorkspaceCard(
        title: _register ? 'Create Account' : 'Sign In',
        description: 'Use example details to preview the form.',
        children: [
          if (_errors.isNotEmpty) ...[
            Semantics(
              liveRegion: true,
              child: WorkspaceNotice(
                'Check the highlighted fields. No login or account creation occurred.',
                '',
                warning: true,
              ),
            ),
            const SizedBox(height: 16),
          ],
          for (final key in [
            _register ? 'name' : null,
            'email',
            'password',
            if (_register) 'confirmation',
          ].whereType<String>()) ...[
            PreviewField(
              fieldKey: 'auth-$key',
              label: switch (key) {
                'name' => 'Full Name',
                'email' => 'Email Address',
                'password' => 'Password',
                _ => 'Confirm Password',
              },
              controller: _fields[key]!,
              focusNode: _focus[key]!,
              error: _errors[key],
              email: key == 'email',
              password: key == 'password' || key == 'confirmation',
              visible: _visible[key] ?? false,
              onToggle: () =>
                  setState(() => _visible[key] = !(_visible[key] ?? false)),
              hint: key == 'email'
                  ? 'name@example.com'
                  : key == 'name'
                  ? 'Example name'
                  : 'Example password',
              onChanged: (_) => setState(() {
                _errors.remove(key);
                _result = false;
              }),
            ),
            const SizedBox(height: 16),
          ],
          if (_register) ...[
            Form(
              key: _registrationKey,
              child: RegistrationHomeFields(
                preview: true,
                isBangladeshi: _isBangladeshi,
                homeUpazilaId: _homeUpazilaId,
                onNationalityChanged: (value) => setState(() {
                  _isBangladeshi = value;
                  _homeUpazilaId = null;
                  _result = false;
                }),
                onHomeUpazilaChanged: (value) => setState(() {
                  _homeUpazilaId = value;
                  _result = false;
                }),
              ),
            ),
            const SizedBox(height: 16),
          ],
          WorkspaceButton(
            _register ? 'Create Account' : 'Sign In',
            buttonKey: const Key('auth-submit'),
            primary: true,
            icon: _register ? 'user' : 'arrow-right',
            onPressed: _submit,
          ),
          const SizedBox(height: 16),
          WorkspaceCopy(
            _register
                ? 'Pilot preview — no account will be created.'
                : 'Pilot preview — no login will occur.',
            center: true,
          ),
          if (_result) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: WorkspaceNotice(
                'Authentication not connected',
                'Authentication is not connected. No login or account creation occurred.',
              ),
            ),
            const SizedBox(height: 8),
            const WorkspaceCopy('Example fields have been cleared.'),
          ],
          const SizedBox(height: 16),
          WorkspaceButton(
            'Back to User Profile',
            icon: 'arrow-left',
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
    ],
  );
}

class PreviewField extends StatelessWidget {
  const PreviewField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.hint,
    this.error,
    this.email = false,
    this.password = false,
    this.visible = false,
    this.required = false,
    this.onToggle,
    super.key,
  });
  final String fieldKey, label;
  final String? hint, error;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool email, password, visible, required;
  final VoidCallback? onToggle;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          HeritageText(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.7,
            ),
          ),
          if (required)
            const HeritageText(
              'Required',
              style: TextStyle(
                fontSize: 9,
                color: Color(0xFFA23E18),
                height: 2,
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      Semantics(
        label: localize(context, label),
        child: TextField(
          key: Key(fieldKey),
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
          obscureText: password && !visible,
          enableSuggestions: !password,
          autocorrect: false,
          autofillHints: const [],
          textCapitalization: TextCapitalization.none,
          decoration: InputDecoration(
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E7E3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEB5737), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFB74026)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFB74026), width: 2),
            ),
            hintText: hint == null ? null : localize(context, hint!),
            errorText: error == null ? null : localize(context, error!),
            errorMaxLines: 5,
            suffixIcon: password
                ? IconButton(
                    tooltip: localize(
                      context,
                      '${visible ? 'Hide' : 'Show'} ${fieldKey.endsWith('confirmation') ? 'confirm password' : 'password'}',
                    ),
                    onPressed: onToggle,
                    icon: ReferenceIcon(visible ? 'eye-off' : 'eye', size: 20),
                  )
                : null,
          ),
        ),
      ),
    ],
  );
}
