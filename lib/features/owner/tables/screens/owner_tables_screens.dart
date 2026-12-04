part of '../../../../app/app.dart';

class OwnerMoreScreen extends StatelessWidget {
  const OwnerMoreScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerSettingsService.instance,
    builder: (context, _) {
      if (!OwnerSettingsService.instance.ownerSessionActive) {
        return const OwnerLoginScreen();
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Restaurant Owner • More')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              RestaurantTableService.restaurantName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Owner tools for your Hossana restaurant',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            _ownerMoreTile(
              context,
              icon: Icons.table_restaurant_rounded,
              title: 'Tables & QR Codes',
              subtitle: 'Manage dining tables and printable codes',
              page: const OwnerTableListScreen(),
            ),
            const SizedBox(height: 10),
            _ownerMoreTile(
              context,
              icon: Icons.settings_outlined,
              title: 'Owner Settings',
              subtitle: 'Account, notifications, preferences and help',
              page: const OwnerSettingsScreen(),
            ),
            _ownerMoreTile(
              context,
              icon: Icons.restaurant_outlined,
              title: 'Restaurant profile',
              subtitle: 'Edit contact, address, service city and details',
              page: const OwnerRestaurantProfileScreen(),
            ),
            _ownerMoreTile(
              context,
              icon: Icons.schedule_rounded,
              title: 'Opening hours',
              subtitle: 'Manage your weekly schedule',
              page: const OwnerOpeningHoursScreen(),
            ),
            _ownerMoreTile(
              context,
              icon: Icons.storefront_outlined,
              title: 'Restaurant status',
              subtitle: 'Open, close or pause ordering',
              page: const OwnerRestaurantStatusScreen(),
            ),
            _ownerMoreTile(
              context,
              icon: Icons.local_offer_outlined,
              title: 'Promotions',
              subtitle: 'Create and manage local demo offers',
              page: const OwnerPromotionsScreen(),
            ),
            _ownerMoreTile(
              context,
              icon: Icons.groups_outlined,
              title: 'Staff Management',
              subtitle: 'Manage staff members and roles',
              page: const OwnerStaffScreen(),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OwnerColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Owner account, settings and table changes are demo data held locally in memory.',
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _ownerMoreTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) => Card(
    child: ListTile(
      minVerticalPadding: 16,
      leading: CircleAvatar(
        backgroundColor: OwnerColors.primary,
        child: Icon(icon, color: OwnerColors.background),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.push(context, AppRoutes.feature(page)),
    ),
  );
}

class OwnerTableListScreen extends StatefulWidget {
  const OwnerTableListScreen({super.key});

  @override
  State<OwnerTableListScreen> createState() => _OwnerTableListScreenState();
}

class _OwnerTableListScreenState extends State<OwnerTableListScreen> {
  final _service = RestaurantTableService.instance;
  final _searchController = TextEditingController();
  String _query = '';
  RestaurantTableStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tables & QR Codes'),
      actions: [
        IconButton(
          tooltip: 'Table details overview',
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: _showOverview,
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add table'),
    ),
    body: AnimatedBuilder(
      animation: _service,
      builder: (context, _) {
        final all = _service.tables;
        final filtered = all.where((table) {
          final matchesSearch = table.number.toLowerCase().contains(
            _query.toLowerCase(),
          );
          return matchesSearch &&
              (_statusFilter == null || table.status == _statusFilter);
        }).toList();
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              _TableSummaryRow(
                total: all.length,
                available: _service.availableCount,
                occupied: _service.occupiedCount,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: 'Search table number',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _StatusFilterChip(
                      label: 'All',
                      selected: _statusFilter == null,
                      onSelected: () => setState(() => _statusFilter = null),
                    ),
                    for (final status in RestaurantTableStatus.values)
                      _StatusFilterChip(
                        label: status.label,
                        selected: _statusFilter == status,
                        onSelected: () =>
                            setState(() => _statusFilter = status),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                _OwnerEmptyState(
                  title: all.isEmpty ? 'No tables yet' : 'No matching tables',
                  message: all.isEmpty
                      ? 'Add your first table to create a QR code for guests.'
                      : 'Try another table number or status filter.',
                  icon: Icons.table_restaurant_outlined,
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 740 ? 2 : 1;
                    if (columns == 1) {
                      return Column(
                        children: [
                          for (final table in filtered)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _RestaurantTableCard(
                                table: table,
                                onEdit: () => _openForm(table: table),
                                onDelete: () => _confirmDelete(table),
                                onDetails: () => _showDetails(table),
                                onQr: () => _openQr(table),
                              ),
                            ),
                        ],
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 195,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemBuilder: (context, index) {
                        final table = filtered[index];
                        return _RestaurantTableCard(
                          table: table,
                          onEdit: () => _openForm(table: table),
                          onDelete: () => _confirmDelete(table),
                          onDetails: () => _showDetails(table),
                          onQr: () => _openQr(table),
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        );
      },
    ),
  );

  void _showOverview() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dining room overview',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '${_service.tables.length} tables · ${_service.availableCount} available · ${_service.occupiedCount} occupied',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openForm({RestaurantTable? table}) async {
    await Navigator.push<void>(
      context,
      AppRoutes.feature(OwnerTableFormScreen(table: table)),
    );
  }

  void _showDetails(RestaurantTable table) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Table ${table.number}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('Seats ${table.capacity} · ${table.status.label}'),
            if (table.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(table.description),
            ],
            const SizedBox(height: 8),
            Text('QR code: ${table.qrActive ? 'Active' : 'Deactivated'}'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _openQr(table);
              },
              icon: const Icon(Icons.qr_code_2_rounded),
              label: const Text('Manage QR code'),
            ),
          ],
        ),
      ),
    );
  }

  void _openQr(RestaurantTable table) => Navigator.push<void>(
    context,
    AppRoutes.feature(OwnerTableQrScreen(tableId: table.id)),
  );

  Future<void> _confirmDelete(RestaurantTable table) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete table ${table.number}?'),
        content: const Text(
          'This also removes its QR code from this device. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete table'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _service.delete(table.id);
      if (mounted) _showMessage('Table ${table.number} deleted.');
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}

class _TableSummaryRow extends StatelessWidget {
  const _TableSummaryRow({
    required this.total,
    required this.available,
    required this.occupied,
  });

  final int total;
  final int available;
  final int occupied;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _TableMetric(
        label: 'Total',
        value: total,
        icon: Icons.table_restaurant_rounded,
      ),
      const SizedBox(width: 8),
      _TableMetric(
        label: 'Available',
        value: available,
        icon: Icons.check_circle_outline,
      ),
      const SizedBox(width: 8),
      _TableMetric(
        label: 'Occupied',
        value: occupied,
        icon: Icons.people_outline,
      ),
    ],
  );
}

class _TableMetric extends StatelessWidget {
  const _TableMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OwnerColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OwnerColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: OwnerColors.primary),
          const SizedBox(height: 5),
          Text('$value', style: Theme.of(context).textTheme.titleMedium),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    ),
  );
}

class _RestaurantTableCard extends StatelessWidget {
  const _RestaurantTableCard({
    required this.table,
    required this.onEdit,
    required this.onDelete,
    required this.onDetails,
    required this.onQr,
  });

  final RestaurantTable table;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDetails;
  final VoidCallback onQr;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: OwnerColors.primary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.table_restaurant_rounded,
                  color: OwnerColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Table ${table.number}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${table.capacity} seats${table.description.isEmpty ? '' : ' · ${table.description}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              _TableStatusBadge(status: table.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                table.qrActive
                    ? Icons.qr_code_2_rounded
                    : Icons.qr_code_rounded,
                size: 17,
                color: table.qrActive
                    ? OwnerColors.primary
                    : OwnerColors.mutedText,
              ),
              const SizedBox(width: 6),
              Text(
                table.qrActive ? 'QR active' : 'QR deactivated',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'View table details',
                onPressed: onDetails,
                icon: const Icon(Icons.info_outline_rounded),
              ),
              IconButton(
                tooltip: 'Manage QR code',
                onPressed: onQr,
                icon: const Icon(Icons.qr_code_2_rounded),
              ),
              PopupMenuButton<String>(
                tooltip: 'More table actions',
                onSelected: (action) {
                  if (action == 'edit') onEdit();
                  if (action == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit table')),
                  PopupMenuItem(value: 'delete', child: Text('Delete table')),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _TableStatusBadge extends StatelessWidget {
  const _TableStatusBadge({required this.status});
  final RestaurantTableStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      RestaurantTableStatus.available => const Color(0xFF2E9D68),
      RestaurantTableStatus.occupied => OwnerColors.primary,
      RestaurantTableStatus.reserved => const Color(0xFFB7791F),
      RestaurantTableStatus.unavailable => OwnerColors.secondaryText,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class OwnerTableFormScreen extends StatefulWidget {
  const OwnerTableFormScreen({super.key, this.table});
  final RestaurantTable? table;

  @override
  State<OwnerTableFormScreen> createState() => _OwnerTableFormScreenState();
}

class _OwnerTableFormScreenState extends State<OwnerTableFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = RestaurantTableService.instance;
  late final TextEditingController _numberController;
  late final TextEditingController _capacityController;
  late final TextEditingController _descriptionController;
  late RestaurantTableStatus _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final table = widget.table;
    _numberController = TextEditingController(text: table?.number ?? '');
    _capacityController = TextEditingController(
      text: table == null ? '' : '${table.capacity}',
    );
    _descriptionController = TextEditingController(
      text: table?.description ?? '',
    );
    _status = table?.status ?? RestaurantTableStatus.available;
  }

  @override
  void dispose() {
    _numberController.dispose();
    _capacityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.table == null ? 'Add table' : 'Edit table'),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _numberController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Table number *',
                hintText: 'For example, 7 or A1',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
              validator: (value) {
                final number = value?.trim() ?? '';
                if (number.isEmpty) return 'Enter a table number.';
                if (!_service.isNumberAvailable(
                  number,
                  excludingId: widget.table?.id,
                )) {
                  return 'That table number is already in use.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Seating capacity *',
                hintText: 'Number of seats',
                prefixIcon: Icon(Icons.people_outline_rounded),
              ),
              validator: (value) {
                final capacity = int.tryParse(value ?? '');
                if (capacity == null || capacity < 1 || capacity > 50) {
                  return 'Enter a capacity from 1 to 50.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Window seat, family table...',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<RestaurantTableStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Table status',
                prefixIcon: Icon(Icons.event_seat_rounded),
              ),
              items: [
                for (final status in RestaurantTableStatus.values)
                  DropdownMenuItem(value: status, child: Text(status.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 26),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.table == null ? 'Save table' : 'Save changes'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    ),
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final messenger = ScaffoldMessenger.of(context);
      final table = widget.table;
      if (table == null) {
        _service.add(
          number: _numberController.text,
          capacity: int.parse(_capacityController.text),
          description: _descriptionController.text,
          status: _status,
        );
      } else {
        _service.update(
          table,
          number: _numberController.text,
          capacity: int.parse(_capacityController.text),
          description: _descriptionController.text,
          status: _status,
        );
      }
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(table == null ? 'Table added.' : 'Table updated.'),
        ),
      );
    } on ArgumentError catch (error) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message?.toString() ?? 'Could not save table.'),
        ),
      );
    } on StateError catch (error) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

class OwnerTableQrScreen extends StatelessWidget {
  const OwnerTableQrScreen({super.key, required this.tableId});
  final String tableId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: RestaurantTableService.instance,
    builder: (context, _) {
      final service = RestaurantTableService.instance;
      final matches = service.tables.where((table) => table.id == tableId);
      if (matches.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Table QR code')),
          body: const _OwnerEmptyState(
            title: 'Table not found',
            message: 'This table may have been deleted.',
            icon: Icons.error_outline_rounded,
          ),
        );
      }
      final table = matches.first;
      return Scaffold(
        appBar: AppBar(title: Text('Table ${table.number} QR')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _PrintableQrCard(table: table, compact: true),
              const SizedBox(height: 20),
              if (!table.qrActive)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: OwnerColors.rating.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'This QR code is deactivated. Guests should not use it to start a dine-in order.',
                  ),
                ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () =>
                    _copyPayload(context, service.qrPayload(table)),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy QR link'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.push<void>(
                  context,
                  AppRoutes.feature(
                    OwnerTableQrPreviewScreen(tableId: table.id),
                  ),
                ),
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Open printable preview'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => _confirmRegenerate(context, table),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Regenerate QR code'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _toggleActive(context, table),
                icon: Icon(
                  table.qrActive
                      ? Icons.block_rounded
                      : Icons.check_circle_outline,
                ),
                label: Text(
                  table.qrActive ? 'Deactivate QR code' : 'Activate QR code',
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _confirmRegenerate(
    BuildContext context,
    RestaurantTable table,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate this QR code?'),
        content: const Text(
          'The current code will stop working and a new unique code will be created.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      RestaurantTableService.instance.regenerateQr(table.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new QR code is ready.')),
        );
      }
    }
  }

  Future<void> _toggleActive(
    BuildContext context,
    RestaurantTable table,
  ) async {
    final activating = !table.qrActive;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(activating ? 'Activate QR code?' : 'Deactivate QR code?'),
        content: Text(
          activating
              ? 'Guests will be able to scan the QR code for this table.'
              : 'Guests should no longer use this table QR code.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(activating ? 'Activate' : 'Deactivate'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      RestaurantTableService.instance.setQrActive(table.id, activating);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              activating ? 'QR code activated.' : 'QR code deactivated.',
            ),
          ),
        );
      }
    }
  }

  void _copyPayload(BuildContext context, String payload) {
    Clipboard.setData(ClipboardData(text: payload));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('QR link copied to clipboard.')),
    );
  }
}

class OwnerTableQrPreviewScreen extends StatelessWidget {
  const OwnerTableQrPreviewScreen({super.key, required this.tableId});
  final String tableId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: RestaurantTableService.instance,
    builder: (context, _) {
      final service = RestaurantTableService.instance;
      final matches = service.tables.where((table) => table.id == tableId);
      final table = matches.isEmpty ? null : matches.first;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Printable QR preview'),
          actions: [
            if (table != null)
              IconButton(
                tooltip: 'Copy QR link',
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: service.qrPayload(table)),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('QR link copied to clipboard.'),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
              ),
          ],
        ),
        body: table == null
            ? const _OwnerEmptyState(
                title: 'Table not found',
                message: 'This table may have been deleted.',
                icon: Icons.error_outline_rounded,
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _PrintableQrCard(table: table),
                  ),
                ),
              ),
      );
    },
  );
}

class _PrintableQrCard extends StatelessWidget {
  const _PrintableQrCard({required this.table, this.compact = false});

  final RestaurantTable table;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 210.0 : 250.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 20 : 28),
      decoration: BoxDecoration(
        color: OwnerColors.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: OwnerColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: OwnerColors.logoOrange,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: OwnerColors.background,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'YO DELIVER',
            style: TextStyle(
              color: OwnerColors.logoOrange,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            RestaurantTableService.restaurantName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: OwnerColors.background,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'TABLE ${table.number}',
            style: const TextStyle(
              color: OwnerColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Opacity(
            opacity: table.qrActive ? 1 : 0.25,
            child: QrImageView(
              data: RestaurantTableService.instance.qrPayload(table),
              version: QrVersions.auto,
              size: size,
              backgroundColor: OwnerColors.primaryText,
              errorCorrectionLevel: QrErrorCorrectLevel.H,
              semanticsLabel: 'YO Deliver QR code for Table ${table.number}',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            table.qrActive ? 'Scan to View Menu' : 'QR CODE DEACTIVATED',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: table.qrActive
                  ? OwnerColors.background
                  : OwnerColors.accent,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Point your phone camera at the code to begin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: OwnerColors.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _OwnerEmptyState extends StatelessWidget {
  const _OwnerEmptyState({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 52, color: OwnerColors.primary),
        const SizedBox(height: 12),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}
