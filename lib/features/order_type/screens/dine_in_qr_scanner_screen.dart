part of '../../../app/app.dart';

enum ScannerState {
  scanning,
  loading,
  permissionRequired,
  success,
  invalidCode,
  wrongVenue,
  error,
}

class DineInQrScannerScreen extends StatefulWidget {
  const DineInQrScannerScreen({super.key, required this.restaurant});

  final PhaseRestaurant restaurant;

  @override
  State<DineInQrScannerScreen> createState() => _DineInQrScannerScreenState();
}

class _DineInQrScannerScreenState extends State<DineInQrScannerScreen>
    with SingleTickerProviderStateMixin {
  ScannerState _state = ScannerState.scanning;
  bool _flashlightOn = false;
  late final AnimationController _scanLineController;
  late final MobileScannerController _cameraController;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [BarcodeFormat.qrCode],
    );
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cameraController.dispose();
    _scanLineController.dispose();
    super.dispose();
  }

  void _processScannedPayload(String payload) {
    if (_state != ScannerState.scanning) return;
    setState(() => _state = ScannerState.loading);
    unawaited(_stopCamera());

    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      final result = parseDineInQrPayload(payload, widget.restaurant);
      if (result.status == DineInQrStatus.wrongRestaurant) {
        setState(() {
          _state = ScannerState.wrongVenue;
          _errorMessage =
              'This table code belongs to a different restaurant. Scan the code at your table.';
        });
        return;
      }
      if (result.status != DineInQrStatus.valid || result.tableNumber == null) {
        setState(() {
          _state = ScannerState.invalidCode;
          _errorMessage =
              'We could not recognize this table code. Check that it is an official YO Deliver QR code and try again.';
        });
        return;
      }

      setState(() => _state = ScannerState.success);
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        Navigator.push(
          context,
          AppRoutes.feature(
            DineInTableConfirmationScreen(
              restaurant: widget.restaurant,
              scannedTableNumber: result.tableNumber!,
              qrPayload: payload,
            ),
          ),
        );
      });
    });
  }

  void _onBarcodeCapture(BarcodeCapture capture) {
    if (_state != ScannerState.scanning) return;
    if (capture.barcodes.isEmpty) {
      setState(() {
        _state = ScannerState.invalidCode;
        _errorMessage = 'No QR information could be read. Please try again.';
      });
      return;
    }
    final payload = capture.barcodes.first.rawValue;
    if (payload == null || payload.trim().isEmpty) {
      setState(() {
        _state = ScannerState.invalidCode;
        _errorMessage =
            'This QR code does not contain readable table information.';
      });
      return;
    }
    _processScannedPayload(payload);
  }

  void _resetToScanning() {
    setState(() {
      _state = ScannerState.scanning;
      _errorMessage = null;
    });
    unawaited(
      _cameraController.start().catchError((Object error) {
        debugPrint('QR camera could not restart: $error');
      }),
    );
  }

  Future<void> _stopCamera() async {
    try {
      await _cameraController.stop();
    } on MobileScannerException catch (error) {
      debugPrint('QR camera could not stop: ${error.errorCode.name}');
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _cameraController.toggleTorch();
      if (mounted) setState(() => _flashlightOn = !_flashlightOn);
    } on MobileScannerException catch (error) {
      debugPrint('QR torch could not be toggled: ${error.errorCode.name}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Flashlight is not available.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          color: AppColors.cardSurface,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Dine-in Scanner',
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: _flashlightOn
                ? 'Turn Flashlight Off'
                : 'Turn Flashlight On',
            icon: Icon(
              _flashlightOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _flashlightOn
                  ? AppColors.rating
                  : AppColors.primaryTextColor,
            ),
            onPressed: _toggleTorch,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Screen Badge & Instructions Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    'Scan Restaurant QR',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.primaryTextColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scan the QR code on your table at ${widget.restaurant.name}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.lightText,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // Scanner Viewfinder Area
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_state == ScannerState.scanning ||
                          _state == ScannerState.loading)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: MobileScanner(
                            controller: _cameraController,
                            onDetect: _onBarcodeCapture,
                            errorBuilder: (context, error) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!mounted) return;
                                setState(() {
                                  _state =
                                      error.errorCode ==
                                          MobileScannerErrorCode
                                              .permissionDenied
                                      ? ScannerState.permissionRequired
                                      : ScannerState.error;
                                  _errorMessage =
                                      _state == ScannerState.permissionRequired
                                      ? 'Allow camera access to scan the table code.'
                                      : 'The camera could not be started. Please retry.';
                                });
                              });
                              return const ColoredBox(
                                color: AppColors.background,
                              );
                            },
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.border),
                          ),
                        ),

                      // State-specific Overlays
                      if (_state == ScannerState.scanning) ...[
                        // Animated Scanning Line
                        AnimatedBuilder(
                          animation: _scanLineController,
                          builder: (context, _) {
                            return Positioned(
                              top: 20 + (_scanLineController.value * 230),
                              left: 15,
                              right: 15,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppColors.ember,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.ember.withValues(
                                        alpha: 0.8,
                                      ),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],

                      if (_state == ScannerState.loading)
                        const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: AppColors.ember),
                              SizedBox(height: 12),
                              Text(
                                'Decoding Table QR...',
                                style: TextStyle(
                                  color: AppColors.pureWhite,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (_state == ScannerState.permissionRequired)
                        _buildPermissionRequiredOverlay(),

                      if (_state == ScannerState.invalidCode ||
                          _state == ScannerState.wrongVenue ||
                          _state == ScannerState.error)
                        _buildErrorOverlay(),

                      if (_state == ScannerState.success)
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xDD000000),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF31C48D),
                              size: 64,
                            ),
                          ),
                        ),

                      // Scanner Frame Corners
                      const _ScannerCorners(cornerColor: AppColors.ember),
                    ],
                  ),
                ),
              ),
            ),

            // Flashlight Status Indicator Pill
            if (_flashlightOn)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.rating.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.rating),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flash_on_rounded,
                      size: 14,
                      color: AppColors.rating,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Torch Enabled',
                      style: TextStyle(
                        color: AppColors.rating,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

            // Instructional Text
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Place the restaurant or table QR code inside the frame.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.lightText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionRequiredOverlay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xE6000000),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.camera_alt_outlined,
            color: AppColors.lightOrange,
            size: 42,
          ),
          const SizedBox(height: 10),
          Text(
            'Camera Permission Required',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.primaryTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'YO Deliver requires camera access to scan your table QR code.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.lightText, fontSize: 11),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: FilledButton(
              onPressed: () {
                _resetToScanning();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ember,
                foregroundColor: AppColors.primaryTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Try again',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final opened = await Geolocator.openAppSettings();
              if (!opened && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open app settings.')),
                );
              }
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xF0000000),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFF98080),
            size: 44,
          ),
          const SizedBox(height: 10),
          Text(
            _state == ScannerState.wrongVenue
                ? 'Wrong Restaurant'
                : (_state == ScannerState.invalidCode
                      ? 'Invalid QR Code'
                      : 'Scanner Error'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFF98080),
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ??
                'Unable to recognize this QR code. Please position the camera properly.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.lightText,
              fontSize: 11,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: _resetToScanning,
              icon: Icon(
                Icons.refresh_rounded,
                size: 16,
                color: AppColors.primaryTextColor,
              ),
              label: Text(
                'Scan Again',
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.ember),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerCorners extends StatelessWidget {
  const _ScannerCorners({required this.cornerColor});
  final Color cornerColor;

  @override
  Widget build(BuildContext context) {
    const length = 28.0;
    const thickness = 4.0;
    return Stack(
      children: [
        // Top Left
        Positioned(
          top: 0,
          left: 0,
          child: _corner(
            top: true,
            left: true,
            length: length,
            thickness: thickness,
          ),
        ),
        // Top Right
        Positioned(
          top: 0,
          right: 0,
          child: _corner(
            top: true,
            left: false,
            length: length,
            thickness: thickness,
          ),
        ),
        // Bottom Left
        Positioned(
          bottom: 0,
          left: 0,
          child: _corner(
            top: false,
            left: true,
            length: length,
            thickness: thickness,
          ),
        ),
        // Bottom Right
        Positioned(
          bottom: 0,
          right: 0,
          child: _corner(
            top: false,
            left: false,
            length: length,
            thickness: thickness,
          ),
        ),
      ],
    );
  }

  Widget _corner({
    required bool top,
    required bool left,
    required double length,
    required double thickness,
  }) {
    return Container(
      width: length,
      height: length,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
          bottom: !top
              ? BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
          left: left
              ? BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
          right: !left
              ? BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
        ),
      ),
    );
  }
}
