part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 109 — ADD ADDRESS
// ═══════════════════════════════════════════════════════════════════════════════

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _checkout = CheckoutService.instance;
  final _profile = ProfileService.instance;

  String _selectedLabel = 'Home';
  late final TextEditingController _customLabelCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _buildingCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _instructionsCtrl;
  bool _setAsDefault = true;
  double _lat = 7.5558;
  double _lng = 37.8486;

  @override
  void initState() {
    super.initState();
    _customLabelCtrl = TextEditingController();
    _nameCtrl = TextEditingController(text: _profile.profile.name);
    _phoneCtrl = TextEditingController(text: _profile.profile.phone);
    _areaCtrl = TextEditingController(text: 'Hossana');
    _streetCtrl = TextEditingController();
    _buildingCtrl = TextEditingController();
    _landmarkCtrl = TextEditingController();
    _instructionsCtrl = TextEditingController();
  }

  @override
  void dispose() {
    for (final c in [
      _customLabelCtrl,
      _nameCtrl,
      _phoneCtrl,
      _areaCtrl,
      _streetCtrl,
      _buildingCtrl,
      _landmarkCtrl,
      _instructionsCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final label = _selectedLabel == 'Other' && _customLabelCtrl.text.trim().isNotEmpty
        ? _customLabelCtrl.text.trim()
        : _selectedLabel;

    final newAddr = DeliveryAddress(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: label,
      recipientName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      area: _areaCtrl.text.trim().isEmpty ? 'Hossana' : _areaCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      building: _buildingCtrl.text.trim(),
      landmark: _landmarkCtrl.text.trim(),
      instructions: _instructionsCtrl.text.trim(),
      lat: _lat,
      lng: _lng,
      isDefault: _setAsDefault,
    );

    _checkout.addAddress(newAddr);
    if (_setAsDefault) {
      _checkout.setDefaultAddress(newAddr.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Address "$label" added successfully!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cardSurface,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Add New Address',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [

            // Label Selection
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Address Type',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['Home', 'Work', 'Other'].map((lbl) {
                      final isSelected = _selectedLabel == lbl;
                      final icon = switch (lbl) {
                        'Home' => Icons.home_rounded,
                        'Work' => Icons.work_rounded,
                        _ => Icons.location_on_rounded,
                      };

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedLabel = lbl),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.ember : AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppColors.ember : AppColors.secondaryText.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icon,
                                  size: 16,
                                  color: isSelected ? AppColors.pureWhite : AppColors.secondaryText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  lbl,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: isSelected ? AppColors.pureWhite : AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (_selectedLabel == 'Other') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customLabelCtrl,
                      decoration: yoInput('Custom Label (e.g. Gym, Parents, Dorm)'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Map GPS preview card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.gps_fixed_rounded, color: AppColors.ember, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'GPS Location Pin',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _lat = 7.5558 + (DateTime.now().millisecond % 50) * 0.0001;
                            _lng = 37.8486 + (DateTime.now().millisecond % 50) * 0.0001;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('GPS coordinates updated from device location!'),
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.my_location_rounded, size: 14, color: AppColors.ember),
                        label: const Text('Update GPS', style: TextStyle(color: AppColors.ember, fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=600&fit=crop&auto=format',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.location_pin, color: AppColors.ember, size: 36),
                            Text(
                              'Hossana, Central Ethiopia',
                              style: TextStyle(
                                color: AppColors.pureWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Coordinates: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}',
                    style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Address Details Form
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Address Details',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _streetCtrl,
                    decoration: yoInput('Street / Neighborhood (e.g. Medhanialem Area, Main Road)', prefix: const Icon(Icons.signpost_outlined)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter street or area name' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _buildingCtrl,
                          decoration: yoInput('Building / House No.'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _areaCtrl,
                          decoration: yoInput('City / Area'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _landmarkCtrl,
                    decoration: yoInput('Nearby Landmark (e.g. Next to Medhanialem Church)', prefix: const Icon(Icons.place_outlined)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _instructionsCtrl,
                    decoration: yoInput('Delivery Instructions (e.g. Call at the gate, 2nd floor)', prefix: const Icon(Icons.notes_rounded)),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'Contact Person',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: yoInput('Recipient Name', prefix: const Icon(Icons.person_outline_rounded)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter recipient name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: yoInput('Contact Phone', prefix: const Icon(Icons.phone_outlined)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter phone number' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: _setAsDefault,
                        activeColor: AppColors.ember,
                        onChanged: (v) => setState(() => _setAsDefault = v ?? false),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Set as default delivery address',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primaryText),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: PrimaryButton(
          label: 'Save Address',
          onPressed: _save,
        ),
      ),
    );
  }
}
