part of '../../../app/app.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});
  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  bool _loading = true;
  String? _message;
  LocationPermission? _permission;
  bool _locationServicesDisabled = false;
  bool? _insideServiceArea;

  @override
  void initState() {
    super.initState();
    unawaited(_detect(automaticRetry: true));
  }

  Future<void> _detect({bool automaticRetry = false}) async {
    setState(() {
      _loading = true;
      _message = null;
      _locationServicesDisabled = false;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) {
          setState(() {
            _loading = false;
            _locationServicesDisabled = true;
            _message = 'Turn on location services to find nearby restaurants.';
          });
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!mounted) return;
      _permission = permission;
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _loading = false;
          _message = 'You can continue browsing without location access.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted) return;
      _insideServiceArea = AppStateConfiguration.isInsideServiceArea(position);
      setState(() {
        _loading = false;
        _message = switch (_insideServiceArea) {
          true => 'Your location is within the delivery area.',
          false =>
            'Delivery is only available within the Hossana service area. You can still browse restaurants and menus.',
          null =>
            'Your location was found. You can browse restaurants and menus while delivery availability is confirmed.',
        };
      });
    } on TimeoutException {
      if (automaticRetry && mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (mounted) await _detect();
        return;
      }
      if (mounted) {
        setState(() {
          _loading = false;
          _message =
              'We could not find your location just now. Try again, or continue browsing.';
        });
      }
    } on LocationServiceDisabledException {
      if (mounted) {
        setState(() {
          _loading = false;
          _locationServicesDisabled = true;
          _message = 'Turn on location services to find nearby restaurants.';
        });
      }
    } on PermissionDeniedException {
      if (mounted) {
        _permission = await Geolocator.checkPermission();
        setState(() {
          _loading = false;
          _message =
              'Allow location access to find nearby restaurants. You can continue browsing without it.';
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Location detection failed: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _loading = false;
          _message =
              'We could not find your location just now. Try again, or continue browsing.';
        });
      }
    }
  }

  void _continue() => Navigator.of(
    context,
  ).pushReplacement(AppRoutes.onboarding(const WelcomeScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: const YoLogo(size: 64),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 188,
                      height: 188,
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 82,
                            color: AppColors.ember,
                          ),
                          Positioned(
                            right: 34,
                            top: 34,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(
                                color: AppColors.lightOrange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 22,
                            bottom: 48,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.deepOrange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _loading
                          ? 'Finding your location'
                          : _insideServiceArea == false
                          ? 'Outside delivery area'
                          : 'Browse YO Deliver',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _message ??
                          'We are finding restaurants and menus near you.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (_loading)
                      const CircularProgressIndicator(
                        color: AppColors.ember,
                        strokeWidth: 3,
                      ),
                  ],
                ),
              ),
              if (!_loading &&
                  (_permission == LocationPermission.denied ||
                      _permission == LocationPermission.deniedForever ||
                      _locationServicesDisabled))
                PermissionRecoveryNotice(
                  permission: _locationServicesDisabled
                      ? 'Location services'
                      : 'Location',
                  message: _message ?? 'Location access is unavailable.',
                  onRetry: () => unawaited(_detect()),
                  showSettings:
                      _permission == LocationPermission.deniedForever ||
                      _locationServicesDisabled,
                  openSettings: _locationServicesDisabled
                      ? Geolocator.openLocationSettings
                      : Geolocator.openAppSettings,
                  onContinue: _continue,
                ),
              if (!_loading)
                PrimaryButton(label: 'Continue', onPressed: _continue),
              if (!_loading)
                TextButton(
                  onPressed: () => unawaited(_detect()),
                  child: const Text('Retry location'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
