import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/citizen_workspace.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'workspace_widgets.dart';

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
    setState(() {
      _errors = errors;
      _result = errors.isEmpty;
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

class AdminRequestScreen extends StatefulWidget {
  const AdminRequestScreen({super.key});
  @override
  State<AdminRequestScreen> createState() => _AdminRequestScreenState();
}

class _AdminRequestScreenState extends State<AdminRequestScreen> {
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _background = TextEditingController();
  final _nameFocus = FocusNode(),
      _emailFocus = FocusNode(),
      _upazilaFocus = FocusNode(),
      _ackFocus = FocusNode(),
      _resultFocus = FocusNode();
  String _district = 'Sylhet', _upazila = '';
  bool _acknowledged = false, _preview = false;
  Map<String, String> _errors = {};
  @override
  void dispose() {
    for (final c in [_name, _email, _background]) {
      c.dispose();
    }
    for (final f in [
      _nameFocus,
      _emailFocus,
      _upazilaFocus,
      _ackFocus,
      _resultFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final errors = validateAdminPreview(
      name: _name.text,
      email: _email.text,
      district: _district,
      upazila: _upazila,
      acknowledged: _acknowledged,
    );
    setState(() {
      _errors = errors;
      _preview = errors.isEmpty;
    });
    if (errors.isNotEmpty) {
      switch (errors.keys.first) {
        case 'name':
          _nameFocus.requestFocus();
        case 'email':
          _emailFocus.requestFocus();
        case 'upazila':
          _upazilaFocus.requestFocus();
        default:
          _ackFocus.requestFocus();
      }
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _resultFocus.requestFocus();
          Scrollable.ensureVisible(
            _resultFocus.context!,
            duration: const Duration(milliseconds: 200),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => CitizenScaffold(
    title: 'Request to Become Admin',
    backPath: '/profile',
    maxWidth: 600,
    children: [
      const WorkspaceHero(
        title: 'Help preserve local heritage',
        bangla: 'স্থানীয় ঐতিহ্য সংরক্ষণে অংশ নিন',
        eyebrow: 'Citizen stewardship',
        description:
            'Tell us about yourself and the area you would like to support.',
      ),
      const WorkspaceNotice(
        'Prototype preview',
        'This application form is a prototype. Requests are not sent, and no admin access is granted. Use example details only.',
      ),
      if (_preview) ...[
        Focus(
          focusNode: _resultFocus,
          child: WorkspaceCard(
            title: 'Request not submitted',
            center: true,
            children: [
              Semantics(
                liveRegion: true,
                child: WorkspaceCopy(
                  'Admin applications are not connected in this prototype. No request was sent and no permissions changed.',
                  center: true,
                ),
              ),
              SizedBox(height: 12),
              WorkspaceCopy(
                'Only Super Admin can approve admin access and assign geographic scope and permissions.',
                center: true,
              ),
            ],
          ),
        ),
        WorkspaceCard(
          title: 'Summary of Entered Request',
          description: 'Read-only preview',
          children: [
            const WorkspaceCopy('Applicant Name'),
            Text(
              _name.text.trim(),
              key: const Key('request-summary-name'),
              style: const TextStyle(fontSize: 14, height: 2),
            ),
            const SizedBox(height: 16),
            const WorkspaceCopy('Preferred Geographic Scope'),
            HeritageText(
              'Sylhet Division · $_district District · $_upazila Upazila',
              style: const TextStyle(fontSize: 14, height: 2),
            ),
            const SizedBox(height: 16),
            const WorkspaceCopy('Preview state'),
            const WorkspaceCopy('Prototype preview — Not submitted'),
          ],
        ),
        WorkspaceButton(
          'Edit Request Details',
          buttonKey: const Key('edit-request'),
          primary: true,
          icon: 'edit',
          onPressed: () {
            setState(() => _preview = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _nameFocus.requestFocus();
            });
          },
        ),
        const WorkspaceCopy(
          'This preview is not saved. Leaving or reloading clears the entered details.',
          center: true,
        ),
      ] else ...[
        if (_errors.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: WorkspaceNotice(
              'Check the highlighted fields before previewing your request.',
              'No request was sent and no permissions changed.',
              warning: true,
            ),
          ),
        WorkspaceCard(
          title: 'Applicant Details',
          icon: 'user',
          description: 'Use example contact details for this preview.',
          children: [
            PreviewField(
              fieldKey: 'request-name',
              label: 'Full Name',
              required: true,
              controller: _name,
              focusNode: _nameFocus,
              hint: 'Example name',
              error: _errors['name'],
              onChanged: (_) => setState(() => _errors.remove('name')),
            ),
            const SizedBox(height: 16),
            PreviewField(
              fieldKey: 'request-email',
              label: 'Email Address',
              required: true,
              controller: _email,
              focusNode: _emailFocus,
              email: true,
              hint: 'name@example.com',
              error: _errors['email'],
              onChanged: (_) => setState(() => _errors.remove('email')),
            ),
            const SizedBox(height: 16),
            PreviewField(
              fieldKey: 'request-background',
              label: 'Background or Community Connection',
              controller: _background,
              hint: 'Local researcher, educator or heritage enthusiast',
              onChanged: (_) {},
            ),
          ],
        ),
        WorkspaceCard(
          title: 'Preferred Geographic Scope',
          icon: 'location',
          description: 'Selected pilot locations within Sylhet Division.',
          children: [
            const WorkspaceCopy('Division'),
            const SizedBox(height: 8),
            const WorkspaceNotice('Sylhet Division', 'Pilot scope'),
            const SizedBox(height: 16),
            const WorkspaceCopy('District'),
            const SizedBox(height: 8),
            WorkspaceTabs(
              labels: pilotRequestUpazilas.keys.toList(),
              selected: _district == 'Sylhet' ? 0 : 1,
              onSelect: (i) => setState(() {
                _district = pilotRequestUpazilas.keys.elementAt(i);
                _upazila = '';
                _errors.remove('upazila');
              }),
            ),
            const SizedBox(height: 16),
            HeritageText(
              'Upazila',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              key: ValueKey('request-upazila-$_district'),
              focusNode: _upazilaFocus,
              initialValue: _upazila.isEmpty ? null : _upazila,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: localize(context, 'Select a pilot upazila'),
                errorText: _errors['upazila'] == null
                    ? null
                    : localize(context, _errors['upazila']!),
                errorMaxLines: 5,
              ),
              items: [
                for (final place in pilotRequestUpazilas[_district]!)
                  DropdownMenuItem(value: place, child: HeritageText(place)),
              ],
              onChanged: (value) => setState(() {
                _upazila = value ?? '';
                _errors.remove('upazila');
              }),
            ),
            const SizedBox(height: 16),
            const WorkspaceNotice(
              'Pilot scope boundaries',
              'These are selected pilot locations, not a complete geographic directory.',
            ),
            const SizedBox(height: 8),
            const WorkspaceCopy(
              'Your preferred area is a request, not an assigned permission.',
            ),
          ],
        ),
        WorkspaceCard(
          title: 'Administrative Responsibilities',
          icon: 'shield',
          description: 'Responsible heritage stewardship.',
          tinted: true,
          children: [
            for (final text in const [
              'Review contributions carefully.',
              'Respect community privacy and sensitive cultural information.',
              'Work only within assigned geographic scope and permissions.',
              'Do not publish unverified claims automatically.',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ReferenceIcon('check', size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: WorkspaceCopy(text)),
                  ],
                ),
              ),
            Material(
              color: Colors.transparent,
              child: CheckboxListTile(
                key: const Key('request-acknowledgement'),
                focusNode: _ackFocus,
                value: _acknowledged,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const HeritageText(
                  adminAcknowledgement,
                  style: TextStyle(fontSize: 12, height: 2),
                ),
                onChanged: (value) => setState(() {
                  _acknowledged = value ?? false;
                  _errors.remove('acknowledgement');
                }),
              ),
            ),
            if (_errors['acknowledgement'] case final message?)
              WorkspaceCopy(message, color: const Color(0xFF8B2718)),
          ],
        ),
        WorkspaceButton(
          'Preview Request',
          buttonKey: const Key('request-submit'),
          coral: true,
          icon: 'check',
          onPressed: _submit,
        ),
        const WorkspaceCopy(
          'Prototype preview — Nothing is sent to a server.',
          center: true,
        ),
      ],
      WorkspaceButton(
        'Back to User Profile',
        icon: 'arrow-left',
        onPressed: () => context.go('/profile'),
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
