part of '../../../app/app.dart';

enum OwnerOrderStatus {
  pending,
  accepted,
  preparing,
  readyForPickup,
  completed,
  rejected,
  cancelled,
}

extension OwnerOrderStatusLabel on OwnerOrderStatus {
  String get label => switch (this) {
    OwnerOrderStatus.pending => 'Pending',
    OwnerOrderStatus.accepted => 'Accepted',
    OwnerOrderStatus.preparing => 'Preparing',
    OwnerOrderStatus.readyForPickup => 'Ready for pickup',
    OwnerOrderStatus.completed => 'Completed',
    OwnerOrderStatus.rejected => 'Rejected',
    OwnerOrderStatus.cancelled => 'Cancelled',
  };

  bool get isFinal =>
      this == OwnerOrderStatus.completed ||
      this == OwnerOrderStatus.rejected ||
      this == OwnerOrderStatus.cancelled;
}

enum OwnerOrderType { delivery, takeaway, dineIn }

extension OwnerOrderTypeLabel on OwnerOrderType {
  String get label => switch (this) {
    OwnerOrderType.delivery => 'Delivery',
    OwnerOrderType.takeaway => 'Takeaway',
    OwnerOrderType.dineIn => 'Dine-in',
  };
}

class OwnerOrderLine {
  const OwnerOrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  double get total => quantity * unitPrice;
}

class OwnerOrder {
  const OwnerOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.amount,
    required this.createdAt,
    required this.status,
    required this.type,
    required this.items,
    required this.paymentMethod,
    required this.paymentStatus,
  });

  final String id;
  final String customerName;
  final String phone;
  final double amount;
  final DateTime createdAt;
  final OwnerOrderStatus status;
  final OwnerOrderType type;
  final List<OwnerOrderLine> items;
  final String paymentMethod;
  final String paymentStatus;

  OwnerOrder copyWith({OwnerOrderStatus? status}) => OwnerOrder(
    id: id,
    customerName: customerName,
    phone: phone,
    amount: amount,
    createdAt: createdAt,
    status: status ?? this.status,
    type: type,
    items: items,
    paymentMethod: paymentMethod,
    paymentStatus: paymentStatus,
  );
}

class OwnerOrdersService extends ChangeNotifier {
  OwnerOrdersService._() {
    final today = DateTime.now();
    _orders.addAll([
      _mockOrder(
        'YD-2051',
        'Liya Tadesse',
        485,
        today,
        OwnerOrderStatus.pending,
        OwnerOrderType.delivery,
        const [
          OwnerOrderLine(name: 'Special Kitfo', quantity: 1, unitPrice: 350),
          OwnerOrderLine(name: 'Fresh Juice', quantity: 1, unitPrice: 135),
        ],
      ),
      _mockOrder(
        'YD-2050',
        'Dawit Alemu',
        720,
        today.subtract(const Duration(minutes: 24)),
        OwnerOrderStatus.accepted,
        OwnerOrderType.takeaway,
        const [OwnerOrderLine(name: 'Doro Wot', quantity: 2, unitPrice: 360)],
      ),
      _mockOrder(
        'YD-2049',
        'Mekdes Girma',
        560,
        today.subtract(const Duration(hours: 1)),
        OwnerOrderStatus.preparing,
        OwnerOrderType.dineIn,
        const [OwnerOrderLine(name: 'Tibs', quantity: 1, unitPrice: 560)],
      ),
      _mockOrder(
        'YD-2048',
        'Yonas Bekele',
        440,
        today.subtract(const Duration(hours: 2)),
        OwnerOrderStatus.readyForPickup,
        OwnerOrderType.delivery,
        const [OwnerOrderLine(name: 'Beyaynetu', quantity: 2, unitPrice: 220)],
      ),
      _mockOrder(
        'YD-2047',
        'Hana Worku',
        350,
        today.subtract(const Duration(hours: 4)),
        OwnerOrderStatus.completed,
        OwnerOrderType.takeaway,
        const [OwnerOrderLine(name: 'Shiro', quantity: 2, unitPrice: 175)],
      ),
      _mockOrder(
        'YD-2046',
        'Samuel Tesfaye',
        680,
        today.subtract(const Duration(days: 1)),
        OwnerOrderStatus.completed,
        OwnerOrderType.delivery,
        const [OwnerOrderLine(name: 'Kitfo', quantity: 2, unitPrice: 340)],
      ),
      _mockOrder(
        'YD-2045',
        'Rahel Ayele',
        310,
        today.subtract(const Duration(hours: 3)),
        OwnerOrderStatus.rejected,
        OwnerOrderType.delivery,
        const [OwnerOrderLine(name: 'Firfir', quantity: 2, unitPrice: 155)],
      ),
      _mockOrder(
        'YD-2044',
        'Abel Fikru',
        260,
        today.subtract(const Duration(days: 2)),
        OwnerOrderStatus.cancelled,
        OwnerOrderType.dineIn,
        const [OwnerOrderLine(name: 'Coffee', quantity: 2, unitPrice: 130)],
      ),
    ]);
  }

  static final instance = OwnerOrdersService._();
  final List<OwnerOrder> _orders = [];

  OwnerOrder _mockOrder(
    String id,
    String customer,
    double amount,
    DateTime date,
    OwnerOrderStatus status,
    OwnerOrderType type,
    List<OwnerOrderLine> items,
  ) => OwnerOrder(
    id: id,
    customerName: customer,
    phone: '+251 911 000 000',
    amount: amount,
    createdAt: date,
    status: status,
    type: type,
    items: items,
    paymentMethod: id == 'YD-2047'
        ? 'Simulated online'
        : type == OwnerOrderType.delivery
        ? 'Cash on delivery'
        : 'Cash',
    paymentStatus: status == OwnerOrderStatus.completed ? 'Paid' : 'Pending',
  );

  List<OwnerOrder> get orders => List.unmodifiable(_orders);
  List<OwnerOrder> get activeOrders =>
      _orders.where((order) => !order.status.isFinal).toList();
  List<OwnerOrder> get completedOrders => _orders
      .where((order) => order.status == OwnerOrderStatus.completed)
      .toList();
  int get pendingCount =>
      _orders.where((order) => order.status == OwnerOrderStatus.pending).length;
  int get completedCount => completedOrders.length;
  double get todayRevenue => _orders
      .where(
        (order) =>
            order.status == OwnerOrderStatus.completed &&
            DateUtils.isSameDay(order.createdAt, DateTime.now()),
      )
      .fold(0, (total, order) => total + order.amount);

  OwnerOrder? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  bool canTransition(OwnerOrderStatus from, OwnerOrderStatus to) =>
      switch (from) {
        OwnerOrderStatus.pending =>
          to == OwnerOrderStatus.accepted ||
              to == OwnerOrderStatus.rejected ||
              to == OwnerOrderStatus.cancelled,
        OwnerOrderStatus.accepted =>
          to == OwnerOrderStatus.preparing || to == OwnerOrderStatus.cancelled,
        OwnerOrderStatus.preparing =>
          to == OwnerOrderStatus.readyForPickup ||
              to == OwnerOrderStatus.cancelled,
        OwnerOrderStatus.readyForPickup =>
          to == OwnerOrderStatus.completed || to == OwnerOrderStatus.cancelled,
        OwnerOrderStatus.completed ||
        OwnerOrderStatus.rejected ||
        OwnerOrderStatus.cancelled => false,
      };

  void updateStatus(String id, OwnerOrderStatus status) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index < 0) throw StateError('Order no longer exists.');
    if (!canTransition(_orders[index].status, status)) {
      throw StateError(
        'An order cannot move from ${_orders[index].status.label} to ${status.label}.',
      );
    }
    _orders[index] = _orders[index].copyWith(status: status);
    notifyListeners();
  }
}

class OwnerLoginScreen extends StatefulWidget {
  const OwnerLoginScreen({super.key});

  @override
  State<OwnerLoginScreen> createState() => _OwnerLoginScreenState();
}

class _OwnerLoginScreenState extends State<OwnerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _rememberMe = true;
  bool _showPassword = false;
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.owner,
    child: Scaffold(
      appBar: AppBar(title: const Text('YO Deliver')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CircleAvatar(
                      radius: 42,
                      backgroundColor: OwnerColors.primary,
                      child: Icon(
                        Icons.storefront_rounded,
                        size: 42,
                        color: OwnerColors.background,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Restaurant Owner',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sign in to manage your restaurant.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 26),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 9,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixText: '+251 ',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) =>
                          RegExp(r'^[79]\d{8}$').hasMatch(value?.trim() ?? '')
                          ? null
                          : 'Enter a valid 9-digit Ethiopian mobile number.',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: !_showPassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _showPassword
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () =>
                              setState(() => _showPassword = !_showPassword),
                          icon: Icon(
                            _showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter your password.'
                          : null,
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _rememberMe,
                      onChanged: (value) =>
                          setState(() => _rememberMe = value ?? false),
                      title: const Text('Remember me'),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Password recovery is a frontend demo only.',
                                ),
                              ),
                            ),
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            OwnerColors.buttonGradientStart,
                            OwnerColors.buttonGradientEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      child: FilledButton(
                        onPressed: _loading ? null : _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: OwnerColors.background,
                          shadowColor: Colors.transparent,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Login'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _OwnerDemoNotice(
                      message:
                          'Sign in with the phone number and password assigned to your restaurant owner account.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await AuthApiService.instance.login(
        phone: '+251${_phone.text}',
        password: _password.text,
        role: 'restaurant_owner',
      );
      OwnerSettingsService.instance.startAuthenticatedSession(
        fullName: user.fullName,
        phone: user.phone,
        email: user.email,
      );
      if (!mounted) return;
      _phone.clear();
      _password.clear();
      Navigator.of(context).pushAndRemoveUntil<void>(
        AppRoutes.feature(const OwnerMainShell()),
        (_) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Owner sign-in returned invalid data.')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

class OwnerMainShell extends StatefulWidget {
  const OwnerMainShell({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<OwnerMainShell> createState() => _OwnerMainShellState();
}

class _OwnerMainShellState extends State<OwnerMainShell> {
  late int _index = widget.initialIndex;

  void selectTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.owner,
    child: AnimatedBuilder(
      animation: OwnerSettingsService.instance,
      builder: (context, _) {
        if (!OwnerSettingsService.instance.ownerSessionActive) {
          return const OwnerLoginScreen();
        }
        final pages = <Widget>[
          const OwnerDashboardScreen(),
          const OwnerOrdersScreen(),
          const OwnerFoodScreen(),
          const OwnerReportsScreen(),
          const OwnerMoreScreen(),
        ];
        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant_menu_rounded),
                label: 'Menu',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Reports',
              ),
              NavigationDestination(
                icon: Icon(Icons.more_horiz_rounded),
                label: 'More',
              ),
            ],
          ),
        );
      },
    ),
  );
}

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = OwnerOrdersService.instance;
    final operations = OwnerRestaurantOperations.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Incoming orders',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () =>
                _ownerPush(context, const OwnerIncomingOrdersScreen()),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([orders, operations]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              'Good ${DateTime.now().hour < 12 ? 'morning' : 'afternoon'}, ${OwnerSettingsService.instance.account.firstName}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            const Text(RestaurantTableService.restaurantName),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: Text('Restaurant ${operations.status.label}'),
                subtitle: Text(
                  operations.status == RestaurantAvailability.open
                      ? 'Currently accepting new orders'
                      : 'Ordering is not currently available',
                ),
                leading: const Icon(Icons.storefront_outlined),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    _ownerPush(context, const OwnerRestaurantStatusScreen()),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _OwnerStatCard(
                  title: "Today's revenue",
                  value: '${_formatEtb(orders.todayRevenue)} ETB',
                  icon: Icons.payments_outlined,
                ),
                _OwnerStatCard(
                  title: 'Total orders',
                  value: '${orders.orders.length}',
                  icon: Icons.receipt_long_outlined,
                ),
                _OwnerStatCard(
                  title: 'Pending orders',
                  value: '${orders.pendingCount}',
                  icon: Icons.hourglass_bottom_rounded,
                ),
                _OwnerStatCard(
                  title: 'Completed',
                  value: '${orders.completedCount}',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent orders',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => _ownerSelectTab(context, 1),
                  child: const Text('View all'),
                ),
              ],
            ),
            for (final order in orders.orders.take(4))
              _OwnerOrderTile(
                order: order,
                onTap: () => _ownerPush(
                  context,
                  OwnerOrderDetailsScreen(orderId: order.id),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Popular food items',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final food in const [
              ('Special Kitfo', 'Traditional · 42 orders'),
              ('Doro Wot', 'Traditional · 35 orders'),
              ('Tibs', 'Grilled · 28 orders'),
            ])
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: OwnerColors.unselectedChip,
                    child: Icon(
                      Icons.restaurant_rounded,
                      color: OwnerColors.primary,
                    ),
                  ),
                  title: Text(food.$1),
                  subtitle: Text(food.$2),
                ),
              ),
            const SizedBox(height: 14),
            Container(
              height: 150,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OwnerColors.cardSurface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sales snapshot · demo'),
                  SizedBox(height: 12),
                  Expanded(child: _OwnerMiniSalesChart()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerStatCard extends StatelessWidget {
  const _OwnerStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 42) / 2,
    child: Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: OwnerColors.primary),
            const SizedBox(height: 10),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _OwnerMiniSalesChart extends StatelessWidget {
  const _OwnerMiniSalesChart();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final height in const [0.35, 0.62, 0.46, 0.9, 0.71, 0.56, 1.0])
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FractionallySizedBox(
              heightFactor: height,
              alignment: Alignment.bottomCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: OwnerColors.primary,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class OwnerOrdersScreen extends StatefulWidget {
  const OwnerOrdersScreen({super.key});

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  final _search = TextEditingController();
  String _query = '';
  OwnerOrderStatus? _status;
  DateTimeRange? _dateRange;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Restaurant Orders'),
      actions: [
        IconButton(
          tooltip: 'Incoming orders',
          onPressed: () =>
              _ownerPush(context, const OwnerIncomingOrdersScreen()),
          icon: const Icon(Icons.notifications_active_outlined),
        ),
      ],
    ),
    body: AnimatedBuilder(
      animation: OwnerOrdersService.instance,
      builder: (context, _) {
        final all = OwnerOrdersService.instance.orders;
        final matches = all.where((order) {
          final textMatch =
              order.id.toLowerCase().contains(_query.toLowerCase()) ||
              order.customerName.toLowerCase().contains(_query.toLowerCase());
          final start = _dateRange == null
              ? null
              : DateTime(
                  _dateRange!.start.year,
                  _dateRange!.start.month,
                  _dateRange!.start.day,
                );
          final endExclusive = _dateRange == null
              ? null
              : DateTime(
                  _dateRange!.end.year,
                  _dateRange!.end.month,
                  _dateRange!.end.day,
                ).add(const Duration(days: 1));
          final inDateRange =
              (start == null || !order.createdAt.isBefore(start)) &&
              (endExclusive == null || order.createdAt.isBefore(endExclusive));
          return textMatch &&
              inDateRange &&
              (_status == null || order.status == _status);
        }).toList();
        final active = matches.where((o) => !o.status.isFinal).toList();
        final history = matches.where((o) => o.status.isFinal).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search order or customer',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<OwnerOrderStatus?>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Filter by status'),
              items: [
                const DropdownMenuItem<OwnerOrderStatus?>(
                  value: null,
                  child: Text('All statuses'),
                ),
                for (final status in OwnerOrderStatus.values)
                  DropdownMenuItem(value: status, child: Text(status.label)),
              ],
              onChanged: (value) => setState(() => _status = value),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _dateRange == null
                        ? 'Any date'
                        : '${_ownerDate(_dateRange!.start)} – ${_ownerDate(_dateRange!.end)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                if (_dateRange != null)
                  IconButton(
                    tooltip: 'Clear date filter',
                    onPressed: () => setState(() => _dateRange = null),
                    icon: const Icon(Icons.clear_rounded),
                  ),
                OutlinedButton.icon(
                  onPressed: _chooseDateRange,
                  icon: const Icon(Icons.date_range_rounded),
                  label: const Text('Date range'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _OwnerOrderSection(
              title: 'Active orders',
              orders: active,
              emptyText: 'No active orders match your search.',
            ),
            const SizedBox(height: 18),
            _OwnerOrderSection(
              title: 'Completed and closed',
              orders: history,
              emptyText: 'No completed orders match your search.',
            ),
          ],
        );
      },
    ),
  );

  Future<void> _chooseDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 730)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (range == null || !mounted) return;
    setState(() => _dateRange = range);
  }
}

class _OwnerOrderSection extends StatelessWidget {
  const _OwnerOrderSection({
    required this.title,
    required this.orders,
    required this.emptyText,
  });

  final String title;
  final List<OwnerOrder> orders;
  final String emptyText;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      if (orders.isEmpty)
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text(emptyText, textAlign: TextAlign.center),
        )
      else
        for (final order in orders)
          _OwnerOrderTile(
            order: order,
            onTap: () =>
                _ownerPush(context, OwnerOrderDetailsScreen(orderId: order.id)),
          ),
    ],
  );
}

class _OwnerOrderTile extends StatelessWidget {
  const _OwnerOrderTile({required this.order, required this.onTap});
  final OwnerOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      onTap: onTap,
      minVerticalPadding: 12,
      title: Text('${order.id} · ${order.customerName}'),
      subtitle: Text(
        '${order.type.label} · ${_ownerDateTime(order.createdAt)}\n${order.status.label}',
      ),
      isThreeLine: true,
      trailing: Text(
        '${_formatEtb(order.amount)} ETB',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
  );
}

class OwnerIncomingOrdersScreen extends StatelessWidget {
  const OwnerIncomingOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerOrdersService.instance,
    builder: (context, _) {
      final incoming = OwnerOrdersService.instance.orders
          .where((order) => order.status == OwnerOrderStatus.pending)
          .toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Incoming orders')),
        body: incoming.isEmpty
            ? const Center(child: Text('You are all caught up.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final order in incoming)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.notifications_active_rounded,
                                  color: OwnerColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'New order ${order.id}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                const Chip(label: Text('NEW')),
                              ],
                            ),
                            Text('${order.customerName} · ${order.type.label}'),
                            Text('${_formatEtb(order.amount)} ETB'),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: () => _confirmDecision(
                                    context,
                                    order,
                                    accept: true,
                                  ),
                                  child: const Text('Accept'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _confirmDecision(
                                    context,
                                    order,
                                    accept: false,
                                  ),
                                  child: const Text('Reject'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      );
    },
  );

  Future<void> _confirmDecision(
    BuildContext context,
    OwnerOrder order, {
    required bool accept,
  }) async {
    final action = accept ? 'Accept' : 'Reject';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$action order ${order.id}?'),
        content: Text(
          'Confirm that you want to ${action.toLowerCase()} this order.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      OwnerOrdersService.instance.updateStatus(
        order.id,
        accept ? OwnerOrderStatus.accepted : OwnerOrderStatus.rejected,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Order ${order.id} ${accept ? 'accepted' : 'rejected'}.',
            ),
          ),
        );
      }
    }
  }
}

class OwnerOrderDetailsScreen extends StatelessWidget {
  const OwnerOrderDetailsScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerOrdersService.instance,
    builder: (context, _) {
      final order = OwnerOrdersService.instance.orderById(orderId);
      if (order == null) {
        return const Scaffold(
          body: Center(child: Text('This order is no longer available.')),
        );
      }
      return Scaffold(
        appBar: AppBar(title: Text('Order ${order.id}')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _OwnerStatusBadge(status: order.status),
            const SizedBox(height: 18),
            Text('Customer', style: Theme.of(context).textTheme.titleMedium),
            Text(order.customerName),
            Text(order.phone),
            const SizedBox(height: 18),
            Text('Order items', style: Theme.of(context).textTheme.titleMedium),
            for (final item in order.items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.name),
                subtitle: Text(
                  'Qty ${item.quantity} · ${_formatEtb(item.unitPrice)} ETB each',
                ),
                trailing: Text('${_formatEtb(item.total)} ETB'),
              ),
            const Divider(),
            _OwnerAccountInfoRow(label: 'Order type', value: order.type.label),
            _OwnerAccountInfoRow(label: 'Payment', value: order.paymentMethod),
            _OwnerAccountInfoRow(
              label: 'Payment status',
              value: order.paymentStatus,
            ),
            _OwnerAccountInfoRow(
              label: 'Placed',
              value: _ownerDateTime(order.createdAt, includeYear: true),
            ),
            _OwnerAccountInfoRow(
              label: 'Order total',
              value: '${_formatEtb(order.amount)} ETB',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: order.status.isFinal
                  ? null
                  : () => _ownerPush(
                      context,
                      OwnerOrderProgressScreen(orderId: order.id),
                    ),
              icon: const Icon(Icons.timeline_rounded),
              label: const Text('Update order progress'),
            ),
          ],
        ),
      );
    },
  );
}

class OwnerOrderProgressScreen extends StatelessWidget {
  const OwnerOrderProgressScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerOrdersService.instance,
    builder: (context, _) {
      final order = OwnerOrdersService.instance.orderById(orderId);
      if (order == null) {
        return const Scaffold(
          body: Center(child: Text('This order is no longer available.')),
        );
      }
      final next = _validNextStatuses(order.status);
      return Scaffold(
        appBar: AppBar(title: Text('Progress · ${order.id}')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _OwnerStatusBadge(status: order.status),
            const SizedBox(height: 16),
            for (final status in OwnerOrderStatus.values)
              ListTile(
                leading: Icon(
                  status.index <= order.status.index
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: status == order.status ? OwnerColors.primary : null,
                ),
                title: Text(status.label),
                trailing: next.contains(status)
                    ? FilledButton(
                        onPressed: () => _updateStatus(context, order, status),
                        child: Text('Set ${status.label}'),
                      )
                    : null,
              ),
            if (next.isEmpty)
              const Text('This order has reached a final status.'),
          ],
        ),
      );
    },
  );

  List<OwnerOrderStatus> _validNextStatuses(OwnerOrderStatus status) =>
      switch (status) {
        OwnerOrderStatus.pending => [
          OwnerOrderStatus.accepted,
          OwnerOrderStatus.rejected,
          OwnerOrderStatus.cancelled,
        ],
        OwnerOrderStatus.accepted => [
          OwnerOrderStatus.preparing,
          OwnerOrderStatus.cancelled,
        ],
        OwnerOrderStatus.preparing => [
          OwnerOrderStatus.readyForPickup,
          OwnerOrderStatus.cancelled,
        ],
        OwnerOrderStatus.readyForPickup => [
          OwnerOrderStatus.completed,
          OwnerOrderStatus.cancelled,
        ],
        OwnerOrderStatus.completed ||
        OwnerOrderStatus.rejected ||
        OwnerOrderStatus.cancelled => const [],
      };

  Future<void> _updateStatus(
    BuildContext context,
    OwnerOrder order,
    OwnerOrderStatus next,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update to ${next.label}?'),
        content: Text('Order ${order.id} will move to ${next.label}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      OwnerOrdersService.instance.updateStatus(order.id, next);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order is now ${next.label.toLowerCase()}.')),
        );
      }
    }
  }
}

class _OwnerStatusBadge extends StatelessWidget {
  const _OwnerStatusBadge({required this.status});
  final OwnerOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status == OwnerOrderStatus.completed
        ? const Color(0xFF2E9D68)
        : status == OwnerOrderStatus.rejected ||
              status == OwnerOrderStatus.cancelled
        ? OwnerColors.accent
        : OwnerColors.primary;
    return Chip(
      label: Text(status.label),
      backgroundColor: color.withValues(alpha: 0.14),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w700),
      side: BorderSide.none,
    );
  }
}

String _formatEtb(num amount) =>
    amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2);

String _ownerDateTime(DateTime value, {bool includeYear = false}) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final year = includeYear ? ', ${value.year}' : '';
  return '${months[value.month - 1]} ${value.day}$year · $hour:$minute ${value.hour < 12 ? 'AM' : 'PM'}';
}

void _ownerPush(BuildContext context, Widget page) {
  Navigator.push<void>(context, AppRoutes.feature(page));
}

void _ownerSelectTab(BuildContext context, int index) {
  final shell = context.findAncestorStateOfType<_OwnerMainShellState>();
  shell?.selectTab(index);
}
