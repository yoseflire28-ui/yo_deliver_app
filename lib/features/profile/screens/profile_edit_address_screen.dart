part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 110 — EDIT ADDRESS
// ═══════════════════════════════════════════════════════════════════════════════

class ProfileEditAddressScreen extends StatefulWidget {
  const ProfileEditAddressScreen({super.key, required this.address});
  final DeliveryAddress address;

  @override
  State<ProfileEditAddressScreen> createState() => _ProfileEditAddressScreenState();
}

class _ProfileEditAddressScreenState extends State<ProfileEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _checkout = CheckoutService.instance;

  late String _selectedLabel;
  late final TextEditingController _customLabelCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _buildingCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _instructionsCtrl;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    final addr = widget.address;
    if (['Home', 'Work'].contains(addr.label)) {
      _selectedLabel = addr.label;
      _customLabelCtrl = TextEditingController();
    } else {
      _selectedLabel = 'Other';
      _customLabelCtrl = TextEditingController(text: addr.label);
    }

    _nameCtrl = TextEditingController(text: addr.recipientName);
    _phoneCtrl = TextEditingController(text: addr.phone);
    _areaCtrl = TextEditingController(text: addr.area);
    _streetCtrl = TextEditingController(text: addr.street);
    _buildingCtrl = TextEditingController(text: addr.building);
    _landmarkCtrl = TextEditingController(text: addr.landmark);
    _instructionsCtrl = TextEditingController(text: addr.instructions);
    _isDefault = addr.isDefault;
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

    widget.address.label = label;
    widget.address.recipientName = _nameCtrl.text.trim();
    widget.address.phone = _phoneCtrl.text.trim();
    widget.address.area = _areaCtrl.text.trim();
    widget.address.street = _streetCtrl.text.trim();
    widget.address.building = _buildingCtrl.text.trim();
    widget.address.landmark = _landmarkCtrl.text.trim();
    widget.address.instructions = _instructionsCtrl.text.trim();
    widget.address.isDefault = _isDefault;

    _checkout.updateAddress(widget.address);
    if (_isDefault) {
      _checkout.setDefaultAddress(widget.address.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Address "$label" updated successfully!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cardSurface,
      ),
    );

    Navigator.pop(context);
  }

  void _delete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Address', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryText)),
        content: Text('Are you sure you want to delete "${widget.address.label}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () {
              _checkout.removeAddress(widget.address.id);
              Navigator.pop(ctx); // dialog
              Navigator.pop(context); // screen
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.deepOrange, fontWeight: FontWeight.w900)),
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
        title: Text(
          'Edit Address',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Delete Address',
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.deepOrange),
            onPressed: _delete,
          ),
        ],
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
                    decoration: yoInput('Street / Neighborhood', prefix: const Icon(Icons.signpost_outlined)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter street name' : null,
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
                    decoration: yoInput('Nearby Landmark', prefix: const Icon(Icons.place_outlined)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _instructionsCtrl,
                    decoration: yoInput('Delivery Instructions', prefix: const Icon(Icons.notes_rounded)),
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
                        value: _isDefault,
                        activeColor: AppColors.ember,
                        onChanged: (v) => setState(() => _isDefault = v ?? false),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Default delivery address',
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
          label: 'Update Address',
          onPressed: _save,
        ),
      ),
    );
  }
}
