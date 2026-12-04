part of '../../../../app/app.dart';

class OwnerSettingsScreen extends StatelessWidget {
  const OwnerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerSettingsService.instance,
    builder: (context, _) {
      if (!OwnerSettingsService.instance.ownerSessionActive) {
        return const OwnerLoginScreen();
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Owner Settings')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const _OwnerSettingsSectionHeader(title: 'ACCOUNT'),
            _OwnerSettingsTile(
              icon: Icons.person_outline_rounded,
              title: 'Owner account',
              subtitle: 'Profile, contact details and restaurant',
              onTap: () => _push(context, const OwnerAccountScreen()),
            ),
            _OwnerSettingsTile(
              icon: Icons.storefront_outlined,
              title: 'Restaurant profile',
              subtitle: 'View the current demo restaurant details',
              onTap: () => _push(context, const OwnerRestaurantProfileScreen()),
            ),
            _OwnerSettingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change password',
              subtitle: 'Password form demonstration only',
              onTap: () => _push(context, const OwnerPasswordScreen()),
            ),
            const _OwnerSettingsSectionHeader(title: 'NOTIFICATIONS'),
            _OwnerSettingsTile(
              icon: Icons.notifications_none_rounded,
              title: 'Notification preferences',
              subtitle: 'Choose which local demo alerts are enabled',
              onTap: () =>
                  _push(context, const OwnerNotificationSettingsScreen()),
            ),
            const _OwnerSettingsSectionHeader(title: 'PREFERENCES'),
            _OwnerSettingsTile(
              icon: Icons.language_rounded,
              title: 'Language and appearance',
              subtitle: 'Use the existing app preferences',
              onTap: () => _push(context, const OwnerPreferencesScreen()),
            ),
            _OwnerSettingsTile(
              icon: Icons.help_outline_rounded,
              title: 'Help and support',
              subtitle: 'Guides and simulated contact form',
              onTap: () => _push(context, const OwnerHelpScreen()),
            ),
            const _OwnerSettingsSectionHeader(title: 'INFORMATION'),
            _OwnerSettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About YO Deliver',
              subtitle: 'App information, terms and privacy demo pages',
              onTap: () => _push(context, const OwnerAboutScreen()),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => _confirmOwnerLogout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: OwnerColors.accent,
                side: const BorderSide(color: OwnerColors.accent),
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _push(BuildContext context, Widget page) {
  Navigator.push<void>(context, AppRoutes.feature(page));
}

Future<void> _confirmOwnerLogout(BuildContext context) async {
  final shouldLogout = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Log Out'),
        ),
      ],
    ),
  );
  if (shouldLogout != true || !context.mounted) return;

  if (!OwnerSettingsService.instance.isDemoSession) {
    try {
      await AuthApiService.instance.logout(role: 'restaurant_owner');
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
  if (!context.mounted) return;
  OwnerApiService.instance.clear();
  OwnerOrdersService.instance.clear();
  OwnerSettingsService.instance.endDemoSession();
  Navigator.of(context).pushAndRemoveUntil<void>(
    AppRoutes.feature(const OwnerLoginScreen()),
    (_) => false,
  );
}

class _OwnerSettingsSectionHeader extends StatelessWidget {
  const _OwnerSettingsSectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: OwnerColors.primary,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );
}

class _OwnerSettingsTile extends StatelessWidget {
  const _OwnerSettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      minVerticalPadding: 13,
      leading: Icon(icon, color: OwnerColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ),
  );
}

class OwnerAccountScreen extends StatelessWidget {
  const OwnerAccountScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerSettingsService.instance,
    builder: (context, _) {
      final account = OwnerSettingsService.instance.account;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Owner account'),
          actions: [
            IconButton(
              tooltip: 'Edit owner account',
              onPressed: () => _push(context, const OwnerEditAccountScreen()),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: OwnerColors.primary,
                    child: Text(
                      account.firstName.characters.first.toUpperCase(),
                      style: const TextStyle(
                        color: OwnerColors.background,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    account.fullName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  const Text('Restaurant Owner • Demo account'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _OwnerAccountInfoRow(label: 'Email', value: account.email),
            _OwnerAccountInfoRow(label: 'Phone', value: account.formattedPhone),
            const _OwnerAccountInfoRow(
              label: 'Restaurant',
              value: RestaurantTableService.restaurantName,
            ),
            const _OwnerAccountInfoRow(
              label: 'Account role',
              value: 'Restaurant Owner',
            ),
            const SizedBox(height: 14),
            const _OwnerDemoNotice(
              message:
                  'This owner profile is mock data held in memory for this demo.',
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _push(context, const OwnerEditAccountScreen()),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit account details'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _OwnerAccountInfoRow extends StatelessWidget {
  const _OwnerAccountInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 104,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}

class OwnerEditAccountScreen extends StatefulWidget {
  const OwnerEditAccountScreen({super.key});

  @override
  State<OwnerEditAccountScreen> createState() => _OwnerEditAccountScreenState();
}

class _OwnerEditAccountScreenState extends State<OwnerEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = OwnerSettingsService.instance;
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final account = _service.account;
    _firstName = TextEditingController(text: account.firstName);
    _lastName = TextEditingController(text: account.lastName);
    _email = TextEditingController(text: account.email);
    _phone = TextEditingController(text: account.phoneDigits);
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit owner account')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _firstName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'First name *'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _lastName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Last name *'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email *'),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 9,
            decoration: const InputDecoration(
              labelText: 'Phone number *',
              prefixText: '+251 ',
              hintText: '9-digit mobile number',
            ),
            validator: (value) {
              if (!RegExp(r'^[79]\d{8}$').hasMatch(value?.trim() ?? '')) {
                return 'Enter a valid 9-digit Ethiopian mobile number.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Save changes'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Cancel'),
          ),
        ],
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    _service.updateAccount(
      firstName: _firstName.text,
      lastName: _lastName.text,
      email: _email.text,
      phoneDigits: _phone.text,
    );
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Owner account updated locally.')),
    );
  }
}

class OwnerPasswordScreen extends StatefulWidget {
  const OwnerPasswordScreen({super.key});

  @override
  State<OwnerPasswordScreen> createState() => _OwnerPasswordScreenState();
}

class _OwnerPasswordScreenState extends State<OwnerPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Change password')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _passwordField(
            controller: _current,
            label: 'Current password',
            visible: _showCurrent,
            onToggle: () => setState(() => _showCurrent = !_showCurrent),
            validator: _requiredPassword,
          ),
          const SizedBox(height: 14),
          _passwordField(
            controller: _newPassword,
            label: 'New password',
            visible: _showNew,
            onToggle: () => setState(() => _showNew = !_showNew),
            onChanged: (_) => setState(() {}),
            validator: (value) {
              if ((value ?? '').length < 8) {
                return 'Use at least 8 characters.';
              }
              return null;
            },
          ),
          const SizedBox(height: 7),
          Text(
            'Password strength: ${_strengthLabel(_newPassword.text)}. Use 8 or more characters and a mix of letters and numbers.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          _passwordField(
            controller: _confirm,
            label: 'Confirm new password',
            visible: _showConfirm,
            onToggle: () => setState(() => _showConfirm = !_showConfirm),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Confirm your new password.';
              }
              if (value != _newPassword.text) return 'Passwords do not match.';
              return null;
            },
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Continue'),
          ),
          const SizedBox(height: 18),
          const _OwnerDemoNotice(
            message:
                'This form does not change or save a password. A real password update requires backend integration.',
          ),
        ],
      ),
    ),
  );

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool visible,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    ValueChanged<String>? onChanged,
  }) => TextFormField(
    controller: controller,
    obscureText: !visible,
    onChanged: onChanged,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: visible ? 'Hide $label' : 'Show $label',
        onPressed: onToggle,
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
      ),
    ),
  );

  String? _requiredPassword(String? value) =>
      value == null || value.isEmpty ? 'This field is required.' : null;

  String _strengthLabel(String password) {
    if (password.isEmpty) return 'not entered';
    final hasLetters = RegExp(r'[A-Za-z]').hasMatch(password);
    final hasDigits = RegExp(r'\d').hasMatch(password);
    if (password.length >= 12 && hasLetters && hasDigits) return 'strong';
    if (password.length >= 8 && hasLetters && hasDigits) return 'good';
    return 'needs improvement';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _current.clear();
    _newPassword.clear();
    _confirm.clear();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Demo only: real password changes require backend integration. Nothing was saved.',
        ),
      ),
    );
  }
}

class OwnerNotificationSettingsScreen extends StatelessWidget {
  const OwnerNotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerSettingsService.instance,
    builder: (context, _) {
      final service = OwnerSettingsService.instance;
      return Scaffold(
        appBar: AppBar(title: const Text('Notification preferences')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const _OwnerDemoNotice(
              message:
                  'These preferences are simulated on this device. They do not enable push notification delivery.',
            ),
            const SizedBox(height: 14),
            Card(
              child: SwitchListTile(
                title: const Text(
                  'Enable all',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                value: service.allNotificationsEnabled,
                onChanged: service.setAllNotifications,
                activeThumbColor: OwnerColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            for (final preference in OwnerNotificationPreference.values)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: SwitchListTile(
                  title: Text(preference.label),
                  value: service.isNotificationEnabled(preference),
                  onChanged: (enabled) =>
                      service.setNotification(preference, enabled),
                  activeThumbColor: OwnerColors.primary,
                ),
              ),
          ],
        ),
      );
    },
  );
}

class OwnerPreferencesScreen extends StatelessWidget {
  const OwnerPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ProfileService.instance,
    builder: (context, _) {
      final service = ProfileService.instance;
      return Scaffold(
        appBar: AppBar(title: const Text('Language and appearance')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<LanguagePreference>(
              initialValue: service.language,
              decoration: const InputDecoration(
                labelText: 'Language',
                prefixIcon: Icon(Icons.language_rounded),
              ),
              items: [
                for (final language in LanguagePreference.values)
                  DropdownMenuItem(
                    value: language,
                    child: Text(language.title),
                  ),
              ],
              onChanged: (language) {
                if (language != null) unawaited(service.setLanguage(language));
              },
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<ThemeModePreference>(
              initialValue: service.themeMode,
              decoration: const InputDecoration(
                labelText: 'Appearance',
                prefixIcon: Icon(Icons.contrast_rounded),
              ),
              items: [
                for (final mode in ThemeModePreference.values)
                  DropdownMenuItem(value: mode, child: Text(mode.title)),
              ],
              onChanged: (mode) {
                if (mode != null) unawaited(service.setThemeMode(mode));
              },
            ),
            const SizedBox(height: 18),
            const _OwnerDemoNotice(
              message:
                  'Language and appearance use the existing YO Deliver app preferences. Some screen text may remain in English.',
            ),
          ],
        ),
      );
    },
  );
}

class OwnerHelpScreen extends StatefulWidget {
  const OwnerHelpScreen({super.key});

  @override
  State<OwnerHelpScreen> createState() => _OwnerHelpScreenState();

  static const _topics = <(String, String)>[
    (
      'How do I manage food?',
      'Open the Menu area to add dishes, update prices and change availability.',
    ),
    (
      'How do I manage orders?',
      'Open Orders to review new requests and update their progress.',
    ),
    (
      'How do I manage restaurant hours?',
      'Restaurant opening hours can be edited in the restaurant operations area.',
    ),
    (
      'How do I manage waiters?',
      'Staff records and roles are managed in Staff Management when that feature is available.',
    ),
    (
      'How do I manage table QR codes?',
      'Open More → Tables & QR Codes to add tables, regenerate codes or view printable previews.',
    ),
  ];
}

class _OwnerHelpScreenState extends State<OwnerHelpScreen> {
  bool _contactSubmitted = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Help and support')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Common questions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final (question, answer) in OwnerHelpScreen._topics)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              title: Text(question),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [Text(answer)],
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _openSupportContact(context),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          label: const Text('Contact support (demo)'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        ),
        const SizedBox(height: 10),
        if (_contactSubmitted) ...[
          const _OwnerDemoNotice(
            message: 'Demo message noted locally. Nothing was sent.',
          ),
          const SizedBox(height: 10),
        ],
        const _OwnerDemoNotice(
          message:
              'The contact form is simulated. It does not send a message or contact a real support team.',
        ),
      ],
    ),
  );

  Future<void> _openSupportContact(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _OwnerContactSupportDialog(
        onSubmit: () {
          Navigator.pop(dialogContext);
          setState(() => _contactSubmitted = true);
        },
      ),
    );
  }
}

class _OwnerContactSupportDialog extends StatefulWidget {
  const _OwnerContactSupportDialog({required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  State<_OwnerContactSupportDialog> createState() =>
      _OwnerContactSupportDialogState();
}

class _OwnerContactSupportDialogState
    extends State<_OwnerContactSupportDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Contact support'),
    content: TextField(
      controller: _controller,
      minLines: 3,
      maxLines: 5,
      maxLength: 500,
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(
        labelText: 'How can we help?',
        alignLabelWithHint: true,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _controller.text.trim().isEmpty ? null : widget.onSubmit,
        child: const Text('Submit demo message'),
      ),
    ],
  );
}

class OwnerAboutScreen extends StatelessWidget {
  const OwnerAboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About YO Deliver')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Image.asset(
            'assets/yo_deliver_icon.png',
            width: 96,
            height: 96,
            errorBuilder: (_, _, _) => const Icon(
              Icons.restaurant_rounded,
              size: 80,
              color: OwnerColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'YO Deliver',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text('Version 1.0.0', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        const Text(
          'YO Deliver helps customers discover food and restaurants, and gives restaurant owners tools to demonstrate local business operations.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 22),
        _OwnerSettingsTile(
          icon: Icons.verified_user_outlined,
          title: 'Privacy information',
          subtitle: 'Local demonstration page',
          onTap: () => _push(
            context,
            const OwnerLegalInfoScreen(
              title: 'Privacy information',
              message:
                  'This demonstration does not define an official privacy policy. No owner settings data from these screens is sent to a server.',
            ),
          ),
        ),
        _OwnerSettingsTile(
          icon: Icons.description_outlined,
          title: 'Terms and conditions',
          subtitle: 'Local demonstration page',
          onTap: () => _push(
            context,
            const OwnerLegalInfoScreen(
              title: 'Terms and conditions',
              message:
                  'Official terms are not configured in this frontend demonstration. This page is informational only.',
            ),
          ),
        ),
        const SizedBox(height: 8),
        const _OwnerDemoNotice(
          message:
              'The About content and legal links are local UI demonstrations, not official legal statements.',
        ),
      ],
    ),
  );
}

class OwnerLegalInfoScreen extends StatelessWidget {
  const OwnerLegalInfoScreen({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

class _OwnerDemoNotice extends StatelessWidget {
  const _OwnerDemoNotice({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: OwnerColors.cardSurface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: OwnerColors.border),
    ),
    child: Text(
      message,
      style: const TextStyle(color: OwnerColors.secondaryText, height: 1.4),
    ),
  );
}
