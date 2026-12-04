part of '../../../app/app.dart';

enum OwnerStaffRole { waiter, manager }

enum OwnerStaffStatus { active, inactive }

extension OwnerStaffRoleLabel on OwnerStaffRole {
  String get label =>
      this == OwnerStaffRole.waiter ? 'Waiter' : 'Restaurant Manager';
}

class OwnerStaffMember {
  const OwnerStaffMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneDigits,
    required this.email,
    required this.role,
    required this.status,
    required this.addedAt,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phoneDigits;
  final String email;
  final OwnerStaffRole role;
  final OwnerStaffStatus status;
  final DateTime addedAt;

  String get fullName => '$firstName $lastName';
  String get formattedPhone =>
      '+251 ${phoneDigits.substring(0, 3)} ${phoneDigits.substring(3, 6)} ${phoneDigits.substring(6)}';

  OwnerStaffMember copyWith({
    String? firstName,
    String? lastName,
    String? phoneDigits,
    String? email,
    OwnerStaffRole? role,
    OwnerStaffStatus? status,
  }) => OwnerStaffMember(
    id: id,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    phoneDigits: phoneDigits ?? this.phoneDigits,
    email: email ?? this.email,
    role: role ?? this.role,
    status: status ?? this.status,
    addedAt: addedAt,
  );
}

class OwnerStaffService extends ChangeNotifier {
  OwnerStaffService._() {
    final now = DateTime.now();
    _staff.addAll([
      OwnerStaffMember(
        id: 'staff-1',
        firstName: 'Senait',
        lastName: 'Mulu',
        phoneDigits: '911000101',
        email: 'senait.demo@yodeliver.example',
        role: OwnerStaffRole.waiter,
        status: OwnerStaffStatus.active,
        addedAt: now.subtract(const Duration(days: 35)),
      ),
      OwnerStaffMember(
        id: 'staff-2',
        firstName: 'Tewodros',
        lastName: 'Bekele',
        phoneDigits: '911000102',
        email: 'tewodros.demo@yodeliver.example',
        role: OwnerStaffRole.manager,
        status: OwnerStaffStatus.active,
        addedAt: now.subtract(const Duration(days: 80)),
      ),
      OwnerStaffMember(
        id: 'staff-3',
        firstName: 'Rahel',
        lastName: 'Ayele',
        phoneDigits: '911000103',
        email: '',
        role: OwnerStaffRole.waiter,
        status: OwnerStaffStatus.inactive,
        addedAt: now.subtract(const Duration(days: 160)),
      ),
    ]);
  }

  static final instance = OwnerStaffService._();
  final List<OwnerStaffMember> _staff = [];
  int _nextId = 4;

  List<OwnerStaffMember> get staff => List.unmodifiable(_staff);
  int get activeCount =>
      _staff.where((member) => member.status == OwnerStaffStatus.active).length;
  int get inactiveCount => _staff.length - activeCount;

  OwnerStaffMember? byId(String id) {
    for (final member in _staff) {
      if (member.id == id) return member;
    }
    return null;
  }

  bool phoneAvailable(String digits, {String? excludingId}) => !_staff.any(
    (member) => member.id != excludingId && member.phoneDigits == digits,
  );

  void save({
    OwnerStaffMember? editing,
    required String firstName,
    required String lastName,
    required String phoneDigits,
    required String email,
    required OwnerStaffRole role,
    required OwnerStaffStatus status,
  }) {
    final first = firstName.trim();
    final last = lastName.trim();
    if (first.isEmpty ||
        last.isEmpty ||
        !RegExp(r'^[79]\d{8}$').hasMatch(phoneDigits)) {
      throw ArgumentError('Complete the required staff details.');
    }
    if (!phoneAvailable(phoneDigits, excludingId: editing?.id)) {
      throw ArgumentError('This phone number is already on the staff list.');
    }
    final member = editing == null
        ? OwnerStaffMember(
            id: 'staff-${_nextId++}',
            firstName: first,
            lastName: last,
            phoneDigits: phoneDigits,
            email: email.trim(),
            role: role,
            status: status,
            addedAt: DateTime.now(),
          )
        : editing.copyWith(
            firstName: first,
            lastName: last,
            phoneDigits: phoneDigits,
            email: email.trim(),
            role: role,
            status: status,
          );
    if (editing == null) {
      _staff.add(member);
    } else {
      final index = _staff.indexWhere((item) => item.id == editing.id);
      if (index < 0) throw StateError('Staff member no longer exists.');
      _staff[index] = member;
    }
    notifyListeners();
  }

  void deactivate(String id) {
    final index = _staff.indexWhere((member) => member.id == id);
    if (index < 0) throw StateError('Staff member no longer exists.');
    _staff[index] = _staff[index].copyWith(status: OwnerStaffStatus.inactive);
    notifyListeners();
  }
}

class OwnerStaffScreen extends StatefulWidget {
  const OwnerStaffScreen({super.key});

  @override
  State<OwnerStaffScreen> createState() => _OwnerStaffScreenState();
}

class _OwnerStaffScreenState extends State<OwnerStaffScreen> {
  final _search = TextEditingController();
  String _query = '';
  OwnerStaffRole? _role;
  OwnerStaffStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Staff Management'),
      actions: [
        IconButton(
          tooltip: 'Staff roles and permissions',
          onPressed: () => _ownerPush(context, const OwnerStaffRolesScreen()),
          icon: const Icon(Icons.admin_panel_settings_outlined),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _ownerPush(context, const OwnerStaffFormScreen()),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text('Add staff'),
    ),
    body: AnimatedBuilder(
      animation: OwnerStaffService.instance,
      builder: (context, _) {
        final service = OwnerStaffService.instance;
        final filtered = service.staff.where((member) {
          final matches = member.fullName.toLowerCase().contains(
            _query.toLowerCase(),
          );
          return matches &&
              (_role == null || member.role == _role) &&
              (_status == null || member.status == _status);
        }).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Wrap(
              spacing: 8,
              children: [
                _ReportMetric(
                  title: 'Total staff',
                  value: '${service.staff.length}',
                ),
                _ReportMetric(title: 'Active', value: '${service.activeCount}'),
                _ReportMetric(
                  title: 'Inactive',
                  value: '${service.inactiveCount}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                hintText: 'Search staff',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<OwnerStaffRole?>(
                    initialValue: _role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: [
                      const DropdownMenuItem<OwnerStaffRole?>(
                        value: null,
                        child: Text('All roles'),
                      ),
                      for (final role in OwnerStaffRole.values)
                        DropdownMenuItem(value: role, child: Text(role.label)),
                    ],
                    onChanged: (value) => setState(() => _role = value),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<OwnerStaffStatus?>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem<OwnerStaffStatus?>(
                        value: null,
                        child: Text('All statuses'),
                      ),
                      DropdownMenuItem(
                        value: OwnerStaffStatus.active,
                        child: Text('Active'),
                      ),
                      DropdownMenuItem(
                        value: OwnerStaffStatus.inactive,
                        child: Text('Inactive'),
                      ),
                    ],
                    onChanged: (value) => setState(() => _status = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No staff members match these filters.'),
              )
            else
              for (final member in filtered)
                Card(
                  child: ListTile(
                    onTap: () => _ownerPush(
                      context,
                      OwnerStaffDetailsScreen(staffId: member.id),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: OwnerColors.primary,
                      child: Text(
                        member.firstName.characters.first,
                        style: const TextStyle(
                          color: OwnerColors.background,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(member.fullName),
                    subtitle: Text(
                      '${member.formattedPhone}\n${member.role.label}',
                    ),
                    isThreeLine: true,
                    trailing: _StaffStatusBadge(status: member.status),
                  ),
                ),
          ],
        );
      },
    ),
  );
}

class _StaffStatusBadge extends StatelessWidget {
  const _StaffStatusBadge({required this.status});
  final OwnerStaffStatus status;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(status.name[0].toUpperCase() + status.name.substring(1)),
    backgroundColor: status == OwnerStaffStatus.active
        ? const Color(0xFF1E3A2A)
        : OwnerColors.unselectedChip,
    labelStyle: TextStyle(
      color: status == OwnerStaffStatus.active
          ? const Color(0xFF75D99B)
          : OwnerColors.secondaryText,
      fontSize: 11,
    ),
    side: BorderSide.none,
  );
}

class OwnerStaffFormScreen extends StatefulWidget {
  const OwnerStaffFormScreen({super.key, this.member});
  final OwnerStaffMember? member;

  @override
  State<OwnerStaffFormScreen> createState() => _OwnerStaffFormScreenState();
}

class _OwnerStaffFormScreenState extends State<OwnerStaffFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _demoCredential = TextEditingController();
  OwnerStaffRole _role = OwnerStaffRole.waiter;
  OwnerStaffStatus _status = OwnerStaffStatus.active;
  bool _showCredential = false;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    _first.text = member?.firstName ?? '';
    _last.text = member?.lastName ?? '';
    _phone.text = member?.phoneDigits ?? '';
    _email.text = member?.email ?? '';
    _role = member?.role ?? OwnerStaffRole.waiter;
    _status = member?.status ?? OwnerStaffStatus.active;
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _email.dispose();
    _demoCredential.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.member == null ? 'Register waiter' : 'Edit staff'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _first,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'First name *'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _last,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Last name *'),
            validator: _required,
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
            ),
            validator: (value) {
              if (!RegExp(r'^[79]\d{8}$').hasMatch(value?.trim() ?? '')) {
                return 'Enter a valid Ethiopian mobile number.';
              }
              if (!OwnerStaffService.instance.phoneAvailable(
                value!.trim(),
                excludingId: widget.member?.id,
              )) {
                return 'This phone number is already registered.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email (optional)'),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isNotEmpty &&
                  !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<OwnerStaffRole>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Staff role'),
            items: [
              for (final role in OwnerStaffRole.values)
                DropdownMenuItem(value: role, child: Text(role.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _role = value);
            },
          ),
          if (widget.member == null) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _demoCredential,
              obscureText: !_showCredential,
              decoration: InputDecoration(
                labelText: 'Temporary demo access credential *',
                helperText:
                    'Used only for this form demonstration; never saved.',
                suffixIcon: IconButton(
                  tooltip: _showCredential
                      ? 'Hide credential'
                      : 'Show credential',
                  onPressed: () =>
                      setState(() => _showCredential = !_showCredential),
                  icon: Icon(
                    _showCredential ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ),
              validator: (value) => (value ?? '').length < 6
                  ? 'Enter at least 6 characters.'
                  : null,
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<OwnerStaffStatus>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Account status'),
            items: const [
              DropdownMenuItem(
                value: OwnerStaffStatus.active,
                child: Text('Active'),
              ),
              DropdownMenuItem(
                value: OwnerStaffStatus.inactive,
                child: Text('Inactive'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _status = value);
            },
          ),
          const SizedBox(height: 18),
          const _OwnerDemoNotice(
            message:
                'Staff access and credentials are mock only. No account invitation or password is sent or saved.',
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: Text(
              widget.member == null ? 'Register staff' : 'Save changes',
            ),
          ),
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
    OwnerStaffService.instance.save(
      editing: widget.member,
      firstName: _first.text,
      lastName: _last.text,
      phoneDigits: _phone.text,
      email: _email.text,
      role: _role,
      status: _status,
    );
    _demoCredential.clear();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.member == null
              ? 'Staff added locally.'
              : 'Staff details updated.',
        ),
      ),
    );
  }
}

class OwnerStaffDetailsScreen extends StatelessWidget {
  const OwnerStaffDetailsScreen({super.key, required this.staffId});
  final String staffId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerStaffService.instance,
    builder: (context, _) {
      final member = OwnerStaffService.instance.byId(staffId);
      if (member == null) {
        return const Scaffold(
          body: Center(child: Text('Staff member not found.')),
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Staff details')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: OwnerColors.primary,
              child: Text(
                member.firstName.characters.first,
                style: const TextStyle(
                  fontSize: 26,
                  color: OwnerColors.background,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              member.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            _OwnerAccountInfoRow(label: 'Phone', value: member.formattedPhone),
            _OwnerAccountInfoRow(
              label: 'Email',
              value: member.email.isEmpty ? 'Not provided' : member.email,
            ),
            _OwnerAccountInfoRow(label: 'Role', value: member.role.label),
            _OwnerAccountInfoRow(
              label: 'Added',
              value: _ownerDate(member.addedAt),
            ),
            _OwnerAccountInfoRow(label: 'Status', value: member.status.name),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () =>
                  _ownerPush(context, OwnerStaffFormScreen(member: member)),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit staff'),
            ),
            OutlinedButton.icon(
              onPressed: member.status == OwnerStaffStatus.active
                  ? () => _deactivate(context, member)
                  : null,
              icon: const Icon(Icons.person_off_outlined),
              label: const Text('Remove staff'),
            ),
          ],
        ),
      );
    },
  );

  Future<void> _deactivate(
    BuildContext context,
    OwnerStaffMember member,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove staff member?'),
        content: Text(
          '${member.fullName} (${member.role.label}) will be removed from the active staff list and marked inactive. Mock order history can remain associated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove staff'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      OwnerStaffService.instance.deactivate(member.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Staff member deactivated.')),
        );
      }
    }
  }
}

class OwnerStaffRolesScreen extends StatelessWidget {
  const OwnerStaffRolesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Staff roles and permissions')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        _RolePermissionCard(
          role: 'Restaurant Owner',
          description:
              'Controls this demo restaurant, owner settings and staff access.',
          icon: Icons.storefront_rounded,
        ),
        _RolePermissionCard(
          role: 'Restaurant Manager',
          description:
              'Helps with restaurant operations and staff coordination.',
          icon: Icons.manage_accounts_outlined,
        ),
        _RolePermissionCard(
          role: 'Waiter',
          description: 'Supports dine-in service and table operations.',
          icon: Icons.support_agent_rounded,
        ),
        SizedBox(height: 12),
        _OwnerDemoNotice(
          message:
              'Staff can only be assigned Waiter or Restaurant Manager. Admin access and other restaurants are not available in this frontend.',
        ),
      ],
    ),
  );
}

class _RolePermissionCard extends StatelessWidget {
  const _RolePermissionCard({
    required this.role,
    required this.description,
    required this.icon,
  });
  final String role;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Icon(icon, color: OwnerColors.primary),
      title: Text(role),
      subtitle: Text(description),
    ),
  );
}
