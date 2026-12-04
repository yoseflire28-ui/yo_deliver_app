part of '../../app/app.dart';

abstract final class AppStateConfiguration {
  static const maintenanceMode = bool.fromEnvironment(
    'YO_MAINTENANCE_MODE',
    defaultValue: false,
  );
  static const maintenanceReturnTime = String.fromEnvironment(
    'YO_MAINTENANCE_RETURN_TIME',
  );

  static final _serviceAreaLatitude = double.tryParse(
    const String.fromEnvironment('YO_SERVICE_AREA_LATITUDE'),
  );
  static final _serviceAreaLongitude = double.tryParse(
    const String.fromEnvironment('YO_SERVICE_AREA_LONGITUDE'),
  );
  static final _serviceAreaRadiusKm = double.tryParse(
    const String.fromEnvironment('YO_SERVICE_AREA_RADIUS_KM'),
  );

  static bool get hasServiceArea =>
      _serviceAreaLatitude != null &&
      _serviceAreaLatitude! >= -90 &&
      _serviceAreaLatitude! <= 90 &&
      _serviceAreaLongitude != null &&
      _serviceAreaLongitude! >= -180 &&
      _serviceAreaLongitude! <= 180 &&
      _serviceAreaRadiusKm != null &&
      _serviceAreaRadiusKm! > 0;

  static bool? isInsideServiceArea(Position position) {
    if (!hasServiceArea) return null;
    final latitude = _serviceAreaLatitude!;
    final longitude = _serviceAreaLongitude!;
    final radiusKm = _serviceAreaRadiusKm!;
    return Geolocator.distanceBetween(
          latitude,
          longitude,
          position.latitude,
          position.longitude,
        ) <=
        radiusKm * 1000;
  }
}

enum DineInQrStatus { valid, invalid, wrongRestaurant }

class DineInQrParseResult {
  const DineInQrParseResult(this.status, {this.tableNumber});

  final DineInQrStatus status;
  final String? tableNumber;
}

DineInQrParseResult parseDineInQrPayload(
  String payload,
  PhaseRestaurant restaurant,
) {
  final parts = payload.trim().split(':');
  if (parts.length != 3 ||
      parts[0].toUpperCase() != 'YODELIVER' ||
      parts[1].isEmpty ||
      parts[2].isEmpty ||
      parts[1].length > 64 ||
      parts[2].length > 24 ||
      !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(parts[1]) ||
      !RegExp(r'^[A-Za-z0-9][A-Za-z0-9 _-]*$').hasMatch(parts[2])) {
    return const DineInQrParseResult(DineInQrStatus.invalid);
  }
  final restaurantKey = parts[1].toLowerCase().replaceAll(
    RegExp(r'[^a-z0-9]'),
    '',
  );
  final expectedKey = restaurant.name.toLowerCase().replaceAll(
    RegExp(r'[^a-z0-9]'),
    '',
  );
  if (restaurantKey != expectedKey) {
    return const DineInQrParseResult(DineInQrStatus.wrongRestaurant);
  }
  return DineInQrParseResult(
    DineInQrStatus.valid,
    tableNumber: parts[2].replaceAll('_', ' ').trim(),
  );
}

void openRestaurant(BuildContext context, PhaseRestaurant restaurant) {
  Navigator.push(
    context,
    AppRoutes.feature(
      restaurant.isAvailable
          ? RestaurantHomeScreen(restaurant: restaurant)
          : RestaurantUnavailableView(restaurant: restaurant),
    ),
  );
}

class AppConnectivityService extends ChangeNotifier {
  AppConnectivityService._();

  static final instance = AppConnectivityService._();

  StreamSubscription<InternetStatus>? _subscription;
  bool _isConnected = true;
  bool _isChecking = true;
  bool _started = false;

  bool get isConnected => _isConnected;
  bool get isChecking => _isChecking;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _subscription = InternetConnection().onStatusChange.listen(
      (status) => _setConnection(status == InternetStatus.connected),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Internet status monitoring failed: $error');
        _setConnection(false);
      },
    );
    await retry();
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _started = false;
  }

  Future<bool> retry() async {
    _isChecking = true;
    notifyListeners();
    try {
      _setConnection(await InternetConnection().hasInternetAccess);
    } catch (error, stackTrace) {
      debugPrint('Internet connectivity check failed: $error\n$stackTrace');
      _setConnection(false);
    } finally {
      _isChecking = false;
      notifyListeners();
    }
    return _isConnected;
  }

  void _setConnection(bool connected) {
    if (_isConnected == connected) return;
    _isConnected = connected;
    notifyListeners();
  }
}

class GlobalStateLayer extends StatefulWidget {
  const GlobalStateLayer({super.key, required this.child});

  final Widget child;

  @override
  State<GlobalStateLayer> createState() => _GlobalStateLayerState();
}

class _GlobalStateLayerState extends State<GlobalStateLayer> {
  final _connectivity = AppConnectivityService.instance;
  bool _dismissedOffline = false;
  bool _previouslyConnected = true;

  @override
  void initState() {
    super.initState();
    _previouslyConnected = _connectivity.isConnected;
    _connectivity.addListener(_onConnectionChanged);
  }

  @override
  void dispose() {
    _connectivity.removeListener(_onConnectionChanged);
    super.dispose();
  }

  void _onConnectionChanged() {
    final connected = _connectivity.isConnected;
    if (connected && !_previouslyConnected) {
      _dismissedOffline = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Connection restored'),
            duration: Duration(seconds: 3),
          ),
        );
      });
    } else if (!connected && _previouslyConnected) {
      _dismissedOffline = false;
    }
    _previouslyConnected = connected;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      if (!_connectivity.isConnected &&
          !_connectivity.isChecking &&
          !_dismissedOffline)
        NoInternetView(
          onRetry: _connectivity.retry,
          onContinueBrowsing: () => setState(() => _dismissedOffline = true),
        ),
    ],
  );
}

class NoInternetView extends StatelessWidget {
  const NoInternetView({
    super.key,
    required this.onRetry,
    required this.onContinueBrowsing,
  });

  final Future<bool> Function() onRetry;
  final VoidCallback onContinueBrowsing;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FoodDishIllustration(size: 210),
                const SizedBox(height: 22),
                const Icon(
                  Icons.wifi_off_rounded,
                  color: AppColors.primary,
                  size: 32,
                ),
                const SizedBox(height: 12),
                const Text(
                  'You’re offline',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.primaryTextColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'An internet connection is unavailable. You can still browse content already available on this device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondaryTextColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Retry connection',
                  onPressed: () async {
                    await onRetry();
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onContinueBrowsing,
                  child: const Text('Continue browsing offline'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class MaintenanceView extends StatelessWidget {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.construction_rounded,
                color: AppColors.primary,
                size: 68,
              ),
              const SizedBox(height: 20),
              const Text(
                'We’ll be back soon',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'YO Deliver is temporarily unavailable while we make improvements.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.secondaryTextColor,
                  height: 1.5,
                ),
              ),
              if (AppStateConfiguration.maintenanceReturnTime.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Expected return: ${AppStateConfiguration.maintenanceReturnTime}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.secondaryTextColor),
                ),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Try again',
                onPressed: () async {
                  final connected = await AppConnectivityService.instance
                      .retry();
                  if (context.mounted && connected) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('The service is still being updated.'),
                      ),
                    );
                  }
                },
              ),
              if (SupportConfiguration.emailAddress.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    final uri = Uri(
                      scheme: 'mailto',
                      path: SupportConfiguration.emailAddress,
                    );
                    final launched = await launchUrl(uri);
                    if (!launched && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Could not open the email application.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Contact support'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class RestaurantUnavailableView extends StatelessWidget {
  const RestaurantUnavailableView({super.key, required this.restaurant});

  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      title: Text(restaurant.name),
      backgroundColor: AppColors.background,
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(
          Icons.store_mall_directory_outlined,
          color: AppColors.primary,
          size: 64,
        ),
        const SizedBox(height: 18),
        const Text(
          'Restaurant temporarily unavailable',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${restaurant.name} is not available right now. You can try again later or choose another restaurant.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.secondaryTextColor,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: 'Try again',
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 16),
        const Text(
          'Available restaurants',
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (final alternative in _restaurants.where(
          (item) => item.isAvailable && item.open,
        ))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.restaurant_rounded,
              color: AppColors.primary,
            ),
            title: Text(alternative.name),
            subtitle: Text(alternative.cuisine),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openRestaurant(context, alternative),
          ),
      ],
    ),
  );
}

class SessionExpiredView extends StatelessWidget {
  const SessionExpiredView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_clock_rounded,
                color: AppColors.primary,
                size: 64,
              ),
              const SizedBox(height: 18),
              const Text(
                'Please sign in again',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your session has ended. Sign in to access your account, or continue browsing as a guest.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.secondaryTextColor,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Sign in',
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  AppRoutes.onboarding(const SignInScreen()),
                  (_) => false,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  AppRoutes.onboarding(const MainShell(isGuest: true)),
                  (_) => false,
                ),
                child: const Text('Continue as guest'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class UnexpectedErrorView extends StatelessWidget {
  const UnexpectedErrorView({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.primary,
                size: 64,
              ),
              const SizedBox(height: 18),
              const Text(
                'Something went wrong',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'We couldn’t complete that action. Please try again or return to browsing.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.secondaryTextColor,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Retry',
                onPressed: onRetry ??
                    () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Go home',
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  AppRoutes.onboarding(const MainShell(isGuest: true)),
                  (_) => false,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(AppRoutes.feature(const ContactSupportScreen())),
                child: const Text('Contact support'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class PermissionRecoveryNotice extends StatelessWidget {
  const PermissionRecoveryNotice({
    super.key,
    required this.permission,
    required this.message,
    required this.onRetry,
    this.showSettings = false,
    this.openSettings,
    this.onContinue,
  });

  final String permission;
  final String message;
  final VoidCallback onRetry;
  final bool showSettings;
  final Future<bool> Function()? openSettings;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$permission permission needed',
                style: const TextStyle(
                  color: AppColors.primaryTextColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(
            color: AppColors.secondaryTextColor,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton(onPressed: onRetry, child: const Text('Retry')),
            if (showSettings)
              TextButton(
                onPressed: () async {
                  final opened =
                      await (openSettings?.call() ??
                          Geolocator.openAppSettings());
                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open app settings.'),
                      ),
                    );
                  }
                },
                child: const Text('Open settings'),
              ),
            if (onContinue != null)
              TextButton(
                onPressed: onContinue,
                child: const Text('Continue browsing'),
              ),
          ],
        ),
      ],
    ),
  );
}

class NoSearchResultsView extends StatelessWidget {
  const NoSearchResultsView({
    super.key,
    required this.query,
    required this.onClear,
    required this.onSearchSuggestion,
  });

  final String query;
  final VoidCallback onClear;
  final ValueChanged<String> onSearchSuggestion;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 68,
            color: AppColors.primary,
          ),
          const SizedBox(height: 14),
          const Text(
            'No matches found',
            style: TextStyle(
              color: AppColors.primaryTextColor,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            query.isEmpty
                ? 'Try a different search, or browse what’s available.'
                : 'We couldn’t find restaurants or food matching “$query”.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryTextColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final suggestion in const ['Ethiopian', 'Coffee', 'Burger'])
                ActionChip(
                  label: Text(suggestion),
                  onPressed: () => onSearchSuggestion(suggestion),
                ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Clear search', onPressed: onClear),
          TextButton(
            onPressed: () => _selectMainTabFromInnerFlow(context, 0),
            child: const Text('Browse restaurants'),
          ),
        ],
      ),
    ),
  );
}

class AppSkeletonBlock extends StatefulWidget {
  const AppSkeletonBlock({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<AppSkeletonBlock> createState() => _AppSkeletonBlockState();
}

class _AppSkeletonBlockState extends State<AppSkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.border.withValues(
          alpha: 0.5 + (_controller.value * 0.35),
        ),
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
    ),
  );
}

class AppLoadingContent extends StatelessWidget {
  const AppLoadingContent({super.key, required this.message, this.rows = 4});

  final String message;
  final int rows;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        message,
        style: const TextStyle(
          color: AppColors.secondaryTextColor,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 16),
      for (var index = 0; index < rows; index++) ...[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const AppSkeletonBlock(width: 52, height: 52, borderRadius: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonBlock(
                      width: index.isEven ? 160 : 120,
                      height: 14,
                    ),
                    const SizedBox(height: 8),
                    const AppSkeletonBlock(width: 210, height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ],
  );
}

class FoodDishIllustration extends StatelessWidget {
  const FoodDishIllustration({super.key, this.size = 180});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _FoodDishPainter()),
  );
}

class _FoodDishPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.58);
    final plateRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.9,
      height: size.height * 0.58,
    );
    canvas.drawOval(plateRect, Paint()..color = const Color(0xFF35312E));
    canvas.drawOval(
      plateRect.deflate(size.width * 0.045),
      Paint()..color = const Color(0xFFF0D7A7),
    );
    canvas.drawOval(
      plateRect.deflate(size.width * 0.105),
      Paint()..color = const Color(0xFFB05B31),
    );

    final injera = Paint()..color = const Color(0xFFD8A45E);
    for (var index = 0; index < 7; index++) {
      final x = size.width * (0.25 + (index % 4) * 0.14);
      final y = size.height * (0.49 + (index ~/ 4) * 0.14);
      canvas.drawCircle(Offset(x, y), size.width * 0.045, injera);
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.34, size.height * 0.57),
        width: size.width * 0.24,
        height: size.height * 0.16,
      ),
      Paint()..color = const Color(0xFF527642),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.65, size.height * 0.52),
        width: size.width * 0.22,
        height: size.height * 0.18,
      ),
      Paint()..color = const Color(0xFFF1B647),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.57, size.height * 0.68),
        width: size.width * 0.28,
        height: size.height * 0.14,
      ),
      Paint()..color = const Color(0xFFE8480C),
    );
    canvas.drawCircle(
      Offset(size.width * 0.42, size.height * 0.48),
      size.width * 0.07,
      Paint()..color = const Color(0xFFFCF6E7),
    );
    canvas.drawCircle(
      Offset(size.width * 0.42, size.height * 0.48),
      size.width * 0.037,
      Paint()..color = const Color(0xFFFFB400),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.92),
        width: size.width * 0.65,
        height: size.height * 0.08,
      ),
      Paint()..color = const Color(0x332E2E2E),
    );
  }

  @override
  bool shouldRepaint(covariant _FoodDishPainter oldDelegate) => false;
}

abstract final class AppStateRecovery {
  static void showSessionExpired(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      AppRoutes.onboarding(const SessionExpiredView()),
      (_) => false,
    );
  }

  static void showUnexpectedError(BuildContext context) {
    Navigator.of(context).push(AppRoutes.feature(const UnexpectedErrorView()));
  }
}
