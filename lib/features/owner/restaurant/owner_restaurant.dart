part of '../../../app/app.dart';

enum RestaurantAvailability { open, closed, temporarilyPaused }

extension RestaurantAvailabilityLabel on RestaurantAvailability {
  String get label => switch (this) {
    RestaurantAvailability.open => 'Open',
    RestaurantAvailability.closed => 'Closed',
    RestaurantAvailability.temporarilyPaused => 'Temporarily paused',
  };
}

class OwnerRestaurantProfileData {
  const OwnerRestaurantProfileData({
    required this.name,
    required this.description,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.region,
    required this.category,
    required this.minimumOrder,
    required this.preparationMinutes,
    required this.logoStyle,
    required this.coverStyle,
  });

  final String name;
  final String description;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String region;
  final String category;
  final double minimumOrder;
  final int preparationMinutes;
  final String logoStyle;
  final String coverStyle;

  OwnerRestaurantProfileData copyWith({
    String? name,
    String? description,
    String? phone,
    String? email,
    String? address,
    String? category,
    double? minimumOrder,
    int? preparationMinutes,
    String? logoStyle,
    String? coverStyle,
  }) => OwnerRestaurantProfileData(
    name: name ?? this.name,
    description: description ?? this.description,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    address: address ?? this.address,
    city: city,
    region: region,
    category: category ?? this.category,
    minimumOrder: minimumOrder ?? this.minimumOrder,
    preparationMinutes: preparationMinutes ?? this.preparationMinutes,
    logoStyle: logoStyle ?? this.logoStyle,
    coverStyle: coverStyle ?? this.coverStyle,
  );
}

class OwnerHoursDay {
  const OwnerHoursDay({
    required this.day,
    required this.opensAt,
    required this.closesAt,
    required this.closed,
  });

  final String day;
  final TimeOfDay opensAt;
  final TimeOfDay closesAt;
  final bool closed;

  int get openMinutes => opensAt.hour * 60 + opensAt.minute;
  int get closeMinutes => closesAt.hour * 60 + closesAt.minute;

  OwnerHoursDay copyWith({
    TimeOfDay? opensAt,
    TimeOfDay? closesAt,
    bool? closed,
  }) => OwnerHoursDay(
    day: day,
    opensAt: opensAt ?? this.opensAt,
    closesAt: closesAt ?? this.closesAt,
    closed: closed ?? this.closed,
  );
}

class OwnerRestaurantOperations extends ChangeNotifier {
  OwnerRestaurantOperations._() {
    _hours.addAll([
      for (final day in const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ])
        OwnerHoursDay(
          day: day,
          opensAt: const TimeOfDay(hour: 9, minute: 0),
          closesAt: const TimeOfDay(hour: 22, minute: 0),
          closed: day == 'Sunday',
        ),
    ]);
  }

  static final instance = OwnerRestaurantOperations._();

  OwnerRestaurantProfileData _profile = const OwnerRestaurantProfileData(
    name: RestaurantTableService.restaurantName,
    description: 'Traditional Ethiopian favourites, prepared fresh in Hossana.',
    phone: '+251 911 000 000',
    email: 'hello@yodeliver.example',
    address: 'Main Road, Hossana',
    city: 'Hossana',
    region: 'Central Ethiopia',
    category: 'Ethiopian',
    minimumOrder: 150,
    preparationMinutes: 30,
    logoStyle: 'red',
    coverStyle: 'gold',
  );
  RestaurantAvailability _status = RestaurantAvailability.open;
  String? _reopeningTime;
  final List<OwnerHoursDay> _hours = [];

  OwnerRestaurantProfileData get profile => _profile;
  RestaurantAvailability get status => _status;
  String? get reopeningTime => _reopeningTime;
  List<OwnerHoursDay> get hours => List.unmodifiable(_hours);

  void updateProfile(OwnerRestaurantProfileData profile) {
    if (profile.city != 'Hossana') {
      throw ArgumentError('The supported delivery city is Hossana.');
    }
    _profile = profile;
    notifyListeners();
  }

  void setStatus(RestaurantAvailability status, {String? reopeningTime}) {
    _status = status;
    _reopeningTime = status == RestaurantAvailability.temporarilyPaused
        ? reopeningTime
        : null;
    notifyListeners();
  }

  void updateHours(String day, OwnerHoursDay updated) {
    final index = _hours.indexWhere((item) => item.day == day);
    if (index < 0) throw StateError('Unknown day of week.');
    if (!updated.closed && updated.closeMinutes <= updated.openMinutes) {
      throw ArgumentError('Closing time must be after opening time.');
    }
    _hours[index] = updated;
    notifyListeners();
  }

  void copyMondayToWeekdays() {
    final monday = _hours.first;
    for (var index = 1; index < _hours.length; index++) {
      _hours[index] = _hours[index].copyWith(
        opensAt: monday.opensAt,
        closesAt: monday.closesAt,
        closed: monday.closed,
      );
    }
    notifyListeners();
  }

  void setAllDaysClosed() {
    for (var index = 0; index < _hours.length; index++) {
      _hours[index] = _hours[index].copyWith(closed: true);
    }
    notifyListeners();
  }
}

class OwnerRestaurantProfileScreen extends StatefulWidget {
  const OwnerRestaurantProfileScreen({super.key});

  @override
  State<OwnerRestaurantProfileScreen> createState() =>
      _OwnerRestaurantProfileScreenState();
}

class _OwnerRestaurantProfileScreenState
    extends State<OwnerRestaurantProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _minimum = TextEditingController();
  final _prep = TextEditingController();
  String _category = 'Ethiopian';
  String _logoStyle = 'red';
  String _coverStyle = 'gold';

  @override
  void initState() {
    super.initState();
    final profile = OwnerRestaurantOperations.instance.profile;
    _name.text = profile.name;
    _description.text = profile.description;
    _phone.text = profile.phone.replaceFirst('+251 ', '');
    _email.text = profile.email;
    _address.text = profile.address;
    _minimum.text = '${profile.minimumOrder}';
    _prep.text = '${profile.preparationMinutes}';
    _category = profile.category;
    _logoStyle = profile.logoStyle;
    _coverStyle = profile.coverStyle;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _minimum.dispose();
    _prep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Restaurant profile'),
      actions: [
        IconButton(
          tooltip: 'Preview restaurant profile',
          onPressed: _preview,
          icon: const Icon(Icons.visibility_outlined),
        ),
      ],
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _OwnerFoodArtwork(style: _coverStyle, height: 150),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _coverStyle,
            decoration: const InputDecoration(labelText: 'Local cover preview'),
            items: const [
              DropdownMenuItem(value: 'gold', child: Text('Warm gold')),
              DropdownMenuItem(value: 'red', child: Text('Chili red')),
              DropdownMenuItem(value: 'green', child: Text('Herb green')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _coverStyle = value);
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: OwnerColors.primary,
                child: Icon(
                  _logoStyle == 'green'
                      ? Icons.eco_rounded
                      : Icons.restaurant_rounded,
                  color: OwnerColors.background,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _logoStyle,
                  decoration: const InputDecoration(
                    labelText: 'Local logo preview',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'red',
                      child: Text('YO Deliver orange'),
                    ),
                    DropdownMenuItem(value: 'green', child: Text('Herb green')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _logoStyle = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Restaurant name *'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _description,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 9,
            decoration: const InputDecoration(
              labelText: 'Contact phone *',
              prefixText: '+251 ',
            ),
            validator: (value) => RegExp(r'^[79]\d{8}$').hasMatch(value ?? '')
                ? null
                : 'Enter a valid Ethiopian mobile number.',
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Restaurant email'),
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
          TextFormField(
            controller: _address,
            decoration: const InputDecoration(labelText: 'Address *'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.location_on_outlined,
              color: OwnerColors.primary,
            ),
            title: Text('Supported delivery city'),
            subtitle: Text('Hossana'),
          ),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Restaurant type'),
            items: const [
              DropdownMenuItem(value: 'Ethiopian', child: Text('Ethiopian')),
              DropdownMenuItem(
                value: 'Coffee house',
                child: Text('Coffee house'),
              ),
              DropdownMenuItem(value: 'Grill', child: Text('Grill')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _minimum,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Minimum order (ETB)'),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              return amount == null || amount < 0
                  ? 'Enter a non-negative amount.'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _prep,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Preparation time (minutes)',
            ),
            validator: (value) {
              final minutes = int.tryParse(value ?? '');
              return minutes == null || minutes < 1
                  ? 'Enter a preparation time above zero.'
                  : null;
            },
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Save profile'),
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
    final profile = OwnerRestaurantOperations.instance.profile;
    OwnerRestaurantOperations.instance.updateProfile(
      profile.copyWith(
        name: _name.text,
        description: _description.text,
        phone: '+251 ${_phone.text}',
        email: _email.text,
        address: _address.text,
        category: _category,
        minimumOrder: double.parse(_minimum.text),
        preparationMinutes: int.parse(_prep.text),
        logoStyle: _logoStyle,
        coverStyle: _coverStyle,
      ),
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Restaurant profile saved locally.')),
    );
  }

  void _preview() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_name.text, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(_description.text),
            const SizedBox(height: 8),
            Text('${_address.text}, Hossana'),
            Text('+251 ${_phone.text}'),
          ],
        ),
      ),
    );
  }
}

class OwnerOpeningHoursScreen extends StatefulWidget {
  const OwnerOpeningHoursScreen({super.key});

  @override
  State<OwnerOpeningHoursScreen> createState() =>
      _OwnerOpeningHoursScreenState();
}

class _OwnerOpeningHoursScreenState extends State<OwnerOpeningHoursScreen> {
  final _operations = OwnerRestaurantOperations.instance;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _operations,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Opening hours'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Schedule actions',
            onSelected: (action) {
              if (action == 'copy') _confirmCopyMonday();
              if (action == 'closed') _confirmCloseAll();
              if (action == 'preview') _previewHours();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'copy',
                child: Text('Copy Monday to weekdays'),
              ),
              PopupMenuItem(
                value: 'closed',
                child: Text('Set all days closed'),
              ),
              PopupMenuItem(value: 'preview', child: Text('Preview schedule')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _OwnerDemoNotice(
            message: 'Weekly opening hours are saved locally for this demo.',
          ),
          const SizedBox(height: 12),
          for (final day in _operations.hours)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        day.day,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        day.closed
                            ? 'Closed'
                            : '${day.opensAt.format(context)} – ${day.closesAt.format(context)}',
                      ),
                      value: !day.closed,
                      activeThumbColor: OwnerColors.primary,
                      onChanged: (open) => _updateDay(day, closed: !open),
                    ),
                    if (!day.closed)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickTime(day, opening: true),
                              icon: const Icon(Icons.wb_sunny_outlined),
                              label: Text(
                                'Opens ${day.opensAt.format(context)}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickTime(day, opening: false),
                              icon: const Icon(Icons.nights_stay_outlined),
                              label: Text(
                                'Closes ${day.closesAt.format(context)}',
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Weekly hours saved locally.')),
              );
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Save weekly hours'),
          ),
        ],
      ),
    ),
  );

  Future<void> _pickTime(OwnerHoursDay day, {required bool opening}) async {
    final initial = opening ? day.opensAt : day.closesAt;
    final selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (selected == null) return;
    final updated = day.copyWith(
      opensAt: opening ? selected : day.opensAt,
      closesAt: opening ? day.closesAt : selected,
    );
    _updateDay(updated);
  }

  void _updateDay(OwnerHoursDay day, {bool? closed}) {
    try {
      _operations.updateHours(day.day, day.copyWith(closed: closed));
    } on ArgumentError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message?.toString() ?? 'Invalid hours.')),
      );
    }
  }

  Future<void> _confirmCopyMonday() async {
    final confirm = await _confirm(
      title: 'Copy Monday hours?',
      message:
          'Monday hours will replace the schedule for Tuesday through Sunday.',
    );
    if (confirm) _operations.copyMondayToWeekdays();
  }

  Future<void> _confirmCloseAll() async {
    final confirm = await _confirm(
      title: 'Set all days closed?',
      message: 'Customers will not be able to place new orders.',
    );
    if (confirm) _operations.setAllDaysClosed();
  }

  Future<bool> _confirm({
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _previewHours() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        shrinkWrap: true,
        children: [
          Text(
            'Weekly schedule',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final day in _operations.hours)
            ListTile(
              title: Text(day.day),
              trailing: Text(
                day.closed
                    ? 'Closed'
                    : '${day.opensAt.format(context)} – ${day.closesAt.format(context)}',
              ),
            ),
        ],
      ),
    );
  }
}

class OwnerRestaurantStatusScreen extends StatelessWidget {
  const OwnerRestaurantStatusScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerRestaurantOperations.instance,
    builder: (context, _) {
      final operations = OwnerRestaurantOperations.instance;
      return Scaffold(
        appBar: AppBar(title: const Text('Restaurant status')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.storefront_rounded,
                  color: OwnerColors.primary,
                ),
                title: Text(operations.status.label),
                subtitle: Text(
                  operations.status == RestaurantAvailability.open
                      ? 'Customers can place new orders.'
                      : 'Customers cannot place new orders while your restaurant is ${operations.status.label.toLowerCase()}.',
                ),
              ),
            ),
            if (operations.reopeningTime != null)
              ListTile(
                leading: const Icon(Icons.schedule_rounded),
                title: Text('Reopens at ${operations.reopeningTime}'),
              ),
            const SizedBox(height: 14),
            for (final status in RestaurantAvailability.values)
              Card(
                child: ListTile(
                  minVerticalPadding: 14,
                  leading: Icon(
                    status == RestaurantAvailability.open
                        ? Icons.check_circle_outline_rounded
                        : status == RestaurantAvailability.closed
                        ? Icons.store_mall_directory_outlined
                        : Icons.pause_circle_outline_rounded,
                    color: status == operations.status
                        ? OwnerColors.primary
                        : null,
                  ),
                  title: Text(status.label),
                  subtitle: Text(
                    status == RestaurantAvailability.open
                        ? 'Start accepting new orders'
                        : 'Stop customers from placing new orders',
                  ),
                  trailing: operations.status == status
                      ? const Icon(
                          Icons.check_rounded,
                          color: OwnerColors.primary,
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: status == operations.status
                      ? null
                      : () => _changeStatus(context, operations, status),
                ),
              ),
            if (operations.status == RestaurantAvailability.temporarilyPaused)
              OutlinedButton.icon(
                onPressed: () => _pickReopening(context, operations),
                icon: const Icon(Icons.schedule_rounded),
                label: Text(
                  operations.reopeningTime == null
                      ? 'Set reopening time'
                      : 'Change reopening time',
                ),
              ),
          ],
        ),
      );
    },
  );

  Future<void> _changeStatus(
    BuildContext context,
    OwnerRestaurantOperations operations,
    RestaurantAvailability status,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${status.label} restaurant?'),
        content: Text(
          status == RestaurantAvailability.open
              ? 'Customers will be able to place new orders.'
              : 'Customers will not be able to place new orders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(status.label),
          ),
        ],
      ),
    );
    if (confirm == true) {
      operations.setStatus(status);
      if (context.mounted &&
          status == RestaurantAvailability.temporarilyPaused) {
        await _pickReopening(context, operations);
      }
    }
  }

  Future<void> _pickReopening(
    BuildContext context,
    OwnerRestaurantOperations operations,
  ) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !context.mounted) return;
    operations.setStatus(
      RestaurantAvailability.temporarilyPaused,
      reopeningTime: time.format(context),
    );
  }
}
