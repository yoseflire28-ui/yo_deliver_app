part of '../../../app/app.dart';

class DeliveryInformationScreen extends StatefulWidget {
  const DeliveryInformationScreen({
    super.key,
    required this.restaurant,
    this.initialData,
  });

  final PhaseRestaurant restaurant;
  final DeliveryDetailsData? initialData;

  @override
  State<DeliveryInformationScreen> createState() =>
      _DeliveryInformationScreenState();
}

class _DeliveryInformationScreenState extends State<DeliveryInformationScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _instructionController;

  bool? _isInsideHossana;
  bool _areaChecked = false;
  bool _checkingServiceArea = false;
  String _selectedLocation = 'Hossana Central Area, Kebele 02';
  String? _selectedQuickInstruction;

  final _formKey = GlobalKey<FormState>();

  static const _quickInstructions = [
    'Near the main road',
    'Call when you arrive',
    'Deliver to the gate',
    'Leave with guard',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialData?.recipientName ?? 'Abebe Kebede',
    );
    _phoneController = TextEditingController(
      text: widget.initialData?.phoneNumber ?? '+251 91 234 5678',
    );
    _addressController = TextEditingController(
      text: widget.initialData?.address ?? 'House 452, Near Hossana Hospital',
    );
    _landmarkController = TextEditingController(
      text: widget.initialData?.landmark ?? 'Opposite Central Commercial Bank',
    );
    _instructionController = TextEditingController(
      text: widget.initialData?.instructions ?? 'Call when you arrive',
    );
    _isInsideHossana = widget.initialData?.isInsideHossana;
    _selectedQuickInstruction = widget.initialData?.instructions;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _instructionController.dispose();
    super.dispose();
  }

  Future<void> _onConfirm() async {
    if (AppStateConfiguration.hasServiceArea) {
      setState(() => _checkingServiceArea = true);
      final areaCheckPassed = await _checkConfiguredServiceArea();
      if (!mounted) return;
      setState(() => _checkingServiceArea = false);
      if (!areaCheckPassed) return;
    }

    if (AppStateConfiguration.hasServiceArea && _isInsideHossana == false) {
      await _showOutsideAreaMessage();
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final deliveryData = DeliveryDetailsData(
      recipientName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      landmark: _landmarkController.text.trim(),
      instructions: _instructionController.text.trim().isEmpty
          ? (_selectedQuickInstruction ?? 'Standard delivery')
          : _instructionController.text.trim(),
      locationName: _selectedLocation,
      isInsideHossana: _isInsideHossana,
    );

    Navigator.push(
      context,
      AppRoutes.feature(
        OrderTypeConfirmationScreen(
          selectionState: OrderTypeSelectionState(
            type: OrderTypeOption.delivery,
            restaurant: widget.restaurant,
            deliveryDetails: deliveryData,
          ),
        ),
      ),
    );
  }

  Future<bool> _checkConfiguredServiceArea() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        await _showLocationRecovery(
          message: 'Turn on location services to check delivery availability.',
          openSettings: Geolocator.openLocationSettings,
          showSettings: true,
        );
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        await _showLocationRecovery(
          message:
              'Location access is needed to check whether delivery is available at this address.',
          showSettings: permission == LocationPermission.deniedForever,
          openSettings: Geolocator.openAppSettings,
        );
        return false;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      final isInside = AppStateConfiguration.isInsideServiceArea(position);
      if (isInside == null) return true;
      _isInsideHossana = isInside;
      _areaChecked = true;
      if (!isInside) await _showOutsideAreaMessage();
      return isInside;
    } on TimeoutException {
      await _showLocationRecovery(
        message: 'We could not confirm this delivery area. Please retry.',
      );
      return false;
    } on LocationServiceDisabledException {
      await _showLocationRecovery(
        message: 'Turn on location services to check delivery availability.',
        openSettings: Geolocator.openLocationSettings,
        showSettings: true,
      );
      return false;
    } on PermissionDeniedException {
      await _showLocationRecovery(
        message: 'Location access is needed to check delivery availability.',
        showSettings: true,
        openSettings: Geolocator.openAppSettings,
      );
      return false;
    } catch (error, stackTrace) {
      debugPrint('Delivery area check failed: $error\n$stackTrace');
      await _showLocationRecovery(
        message: 'We could not check this delivery area. Please retry.',
      );
      return false;
    }
  }

  Future<void> _showLocationRecovery({
    required String message,
    Future<bool> Function()? openSettings,
    bool showSettings = false,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: const Text('Location check needed'),
        content: PermissionRecoveryNotice(
          permission: 'Location',
          message: message,
          onRetry: () {
            Navigator.pop(dialogContext);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) unawaited(_onConfirm());
            });
          },
          showSettings: showSettings,
          openSettings: openSettings,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Not now'),
          ),
        ],
      ),
    );
  }

  Future<void> _showOutsideAreaMessage() async {
    if (mounted) setState(() {});
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        icon: const Icon(
          Icons.location_off_outlined,
          color: AppColors.primary,
          size: 38,
        ),
        title: const Text('Outside Hossana service area'),
        content: const Text(
          'Delivery is currently available only within the supported Hossana service area. You can still browse restaurants and menus.',
          style: TextStyle(color: AppColors.secondaryTextColor, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Change address'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const YoLogo(size: 34),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(
                      'Delivery Information',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Confirm where you want your order delivered.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Map & GPS Location Section
                    _buildMapSection(context),
                    const SizedBox(height: 16),

                    // Outside Hossana Warning (if toggled)
                    if (AppStateConfiguration.hasServiceArea &&
                        _isInsideHossana == false) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE8E8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF8B4B4)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFE02424),
                              size: 22,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Delivery Unavailable',
                                    style: TextStyle(
                                      color: Color(0xFF9B1C1C),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'YO Deliver is currently only available within Hossana. Please adjust your pin inside Hossana to continue.',
                                    style: TextStyle(
                                      color: Color(0xFF9B1C1C),
                                      fontSize: 12,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Recipient Name
                    Text(
                      'Recipient Name',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: yoInput(
                        'Full Name',
                        hint: 'e.g. Abebe Kebede',
                        prefix: Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter recipient name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Phone Number
                    Text(
                      'Phone Number',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: yoInput(
                        'Phone',
                        hint: '+251 9XX XXX XXX',
                        prefix: Icon(
                          Icons.phone_outlined,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter contact phone number';
                        }
                        if (val.trim().length < 9) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Delivery Address
                    Text(
                      'Delivery Address',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _addressController,
                      decoration: yoInput(
                        'Street / House / Kebele',
                        hint: 'e.g. House 452, Near Hossana Hospital',
                        prefix: Icon(
                          Icons.home_outlined,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter delivery address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Landmark / Nearby location
                    Text(
                      'Landmark or Nearby Place',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _landmarkController,
                      decoration: yoInput(
                        'Nearby Landmark',
                        hint: 'e.g. Opposite Central Commercial Bank',
                        prefix: Icon(
                          Icons.pin_drop_outlined,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Additional Delivery Instructions
                    Text(
                      'Delivery Instructions',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickInstructions.map((text) {
                        final isSelected = _selectedQuickInstruction == text;
                        return ChoiceChip(
                          label: Text(text),
                          selected: isSelected,
                          selectedColor: AppColors.ember,
                          backgroundColor: AppColors.cardSurface,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.ember
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.primaryTextColor
                                : AppColors.primaryText,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedQuickInstruction = selected
                                  ? text
                                  : null;
                              if (selected) {
                                _instructionController.text = text;
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _instructionController,
                      maxLines: 2,
                      decoration: yoInput(
                        'Custom Notes for Rider',
                        hint:
                            'e.g. Ring the bell twice or call before arriving',
                        prefix: Icon(
                          Icons.notes_rounded,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Bottom CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: PrimaryButton(
                key: const Key('confirm-delivery-location-button'),
                label: 'Confirm Delivery Location',
                loading: _checkingServiceArea,
                onPressed: _checkingServiceArea ? null : _onConfirm,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Location illustration and service-area status.
          SizedBox(
            height: 150,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Map background representation
                CustomPaint(
                  painter: _HossanaMapPainter(
                    isInsideHossana: _areaChecked ? _isInsideHossana : null,
                  ),
                ),
                // Location Pin with pulse
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _isInsideHossana == false
                              ? const Color(0xFFE02424)
                              : AppColors.ember,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  (_isInsideHossana == false
                                          ? const Color(0xFFE02424)
                                          : AppColors.ember)
                                      .withValues(alpha: 0.35),
                              blurRadius: 14,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primaryTextColor,
                          size: 24,
                        ),
                      ),
                      Container(
                        width: 8,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0x40000000),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_areaChecked)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isInsideHossana == true
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            size: 14,
                            color: _isInsideHossana == true
                                ? AppColors.primary
                                : const Color(0xFFF8B4B4),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _isInsideHossana == true
                                ? 'Hossana service area'
                                : 'Outside service area',
                            style: const TextStyle(
                              color: AppColors.primaryTextColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Location details footer with adjust action
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(
                  Icons.gps_fixed_rounded,
                  color: AppColors.ember,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery address',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _selectedLocation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HossanaMapPainter extends CustomPainter {
  const _HossanaMapPainter({required this.isInsideHossana});
  final bool? isInsideHossana;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF1EAE2);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final roadPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height * 0.35);
    path.lineTo(size.width, size.height * 0.35);

    path.moveTo(size.width * 0.45, 0);
    path.lineTo(size.width * 0.45, size.height);

    path.moveTo(0, size.height * 0.75);
    path.lineTo(size.width * 0.75, size.height * 0.75);

    path.moveTo(size.width * 0.75, size.height * 0.35);
    path.lineTo(size.width * 0.85, size.height);
    canvas.drawPath(path, roadPaint);

    if (isInsideHossana != null) {
      final zoneRadius = size.width * 0.38;
      final zoneColor = isInsideHossana!
          ? AppColors.ember
          : const Color(0xFFE02424);
      final zonePaint = Paint()
        ..color = zoneColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        zoneRadius,
        zonePaint,
      );

      final zoneBorder = Paint()
        ..color = zoneColor.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        zoneRadius,
        zoneBorder,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HossanaMapPainter oldDelegate) =>
      oldDelegate.isInsideHossana != isInsideHossana;
}
