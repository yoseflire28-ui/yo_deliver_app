part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 67 — SELECT DELIVERY ADDRESS
// ═══════════════════════════════════════════════════════════════════════════════

class SelectDeliveryAddressScreen extends StatefulWidget {
  const SelectDeliveryAddressScreen({super.key});

  @override
  State<SelectDeliveryAddressScreen> createState() => _SelectDeliveryAddressScreenState();
}

class _SelectDeliveryAddressScreenState extends State<SelectDeliveryAddressScreen> {
  final _checkout = CheckoutService.instance;

  void _selectAddress(DeliveryAddress addr) {
    _checkout.selectAddress(addr);
    Navigator.pop(context);
  }

  void _openAddNew() {
    Navigator.push(context, AppRoutes.feature(const AddNewAddressScreen()));
  }

  void _openEdit(DeliveryAddress addr) {
    Navigator.push(context, AppRoutes.feature(EditAddressScreen(address: addr)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('Select Address', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: _checkout,
        builder: (ctx, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_checkout.addresses.isEmpty)
              _NoAddressesYet(onAdd: _openAddNew)
            else ...[
              Text('Saved Addresses', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
              const SizedBox(height: 14),
              ..._checkout.addresses.map((addr) => _AddressCard(
                address: addr,
                isSelected: _checkout.selectedAddress?.id == addr.id,
                onTap: () => _selectAddress(addr),
                onEdit: () => _openEdit(addr),
              )),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: _openAddNew,
              icon: const Icon(Icons.add_location_rounded, color: AppColors.ember),
              label: const Text('Add New Address', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.ember, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoAddressesYet extends StatelessWidget {
  const _NoAddressesYet({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.location_off_rounded, size: 64, color: AppColors.lightOrange),
        const SizedBox(height: 16),
        Text('No saved addresses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
        const SizedBox(height: 8),
        Text('Add your first delivery address to continue.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.secondaryText)),
        const SizedBox(height: 24),
        PrimaryButton(label: '+ Add Address', onPressed: onAdd),
        const SizedBox(height: 40),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 68 — ADD NEW ADDRESS
// ═══════════════════════════════════════════════════════════════════════════════

class AddNewAddressScreen extends StatefulWidget {
  const AddNewAddressScreen({super.key});

  @override
  State<AddNewAddressScreen> createState() => _AddNewAddressScreenState();
}

class _AddNewAddressScreenState extends State<AddNewAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController(text: 'Home');
  final _nameCtrl = TextEditingController(text: 'Yosef Tesfaye');
  final _phoneCtrl = TextEditingController(text: '+251 912 345 678');
  final _areaCtrl = TextEditingController(text: 'Hossana');
  final _streetCtrl = TextEditingController();
  final _buildingCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _instrCtrl = TextEditingController();

  @override
  void dispose() {
    for (final c in [_labelCtrl, _nameCtrl, _phoneCtrl, _areaCtrl, _streetCtrl, _buildingCtrl, _landmarkCtrl, _instrCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _openMap() {
    Navigator.push(context, AppRoutes.feature(const AddressMapScreen()));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final addr = DeliveryAddress(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: _labelCtrl.text.trim(),
      recipientName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      area: _areaCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      building: _buildingCtrl.text.trim(),
      landmark: _landmarkCtrl.text.trim(),
      instructions: _instrCtrl.text.trim(),
    );
    CheckoutService.instance.addAddress(addr);
    CheckoutService.instance.selectAddress(addr);
    Navigator.pop(context);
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
        title: Text('Add New Address', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            _AddressFormFields(
              labelCtrl: _labelCtrl,
              nameCtrl: _nameCtrl,
              phoneCtrl: _phoneCtrl,
              areaCtrl: _areaCtrl,
              streetCtrl: _streetCtrl,
              buildingCtrl: _buildingCtrl,
              landmarkCtrl: _landmarkCtrl,
              instrCtrl: _instrCtrl,
              onOpenMap: _openMap,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _AddressActionBar(onSave: _save, label: 'Save Address'),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 69 — EDIT ADDRESS
// ═══════════════════════════════════════════════════════════════════════════════

class EditAddressScreen extends StatefulWidget {
  const EditAddressScreen({super.key, required this.address});
  final DeliveryAddress address;

  @override
  State<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends State<EditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _buildingCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _instrCtrl;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.address.label);
    _nameCtrl = TextEditingController(text: widget.address.recipientName);
    _phoneCtrl = TextEditingController(text: widget.address.phone);
    _areaCtrl = TextEditingController(text: widget.address.area);
    _streetCtrl = TextEditingController(text: widget.address.street);
    _buildingCtrl = TextEditingController(text: widget.address.building);
    _landmarkCtrl = TextEditingController(text: widget.address.landmark);
    _instrCtrl = TextEditingController(text: widget.address.instructions);
  }

  @override
  void dispose() {
    for (final c in [_labelCtrl, _nameCtrl, _phoneCtrl, _areaCtrl, _streetCtrl, _buildingCtrl, _landmarkCtrl, _instrCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _openMap() {
    Navigator.push(context, AppRoutes.feature(const AddressMapScreen()));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.address.copyWith(
      label: _labelCtrl.text.trim(),
      recipientName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      area: _areaCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      building: _buildingCtrl.text.trim(),
      landmark: _landmarkCtrl.text.trim(),
      instructions: _instrCtrl.text.trim(),
    );
    CheckoutService.instance.updateAddress(updated);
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
        title: Text('Edit Address', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              CheckoutService.instance.removeAddress(widget.address.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.deepOrange, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            _AddressFormFields(
              labelCtrl: _labelCtrl,
              nameCtrl: _nameCtrl,
              phoneCtrl: _phoneCtrl,
              areaCtrl: _areaCtrl,
              streetCtrl: _streetCtrl,
              buildingCtrl: _buildingCtrl,
              landmarkCtrl: _landmarkCtrl,
              instrCtrl: _instrCtrl,
              onOpenMap: _openMap,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _AddressActionBar(onSave: _save, label: 'Update Address'),
    );
  }
}

// ── Shared form fields widget ──────────────────────────────────────────────────

class _AddressFormFields extends StatelessWidget {
  const _AddressFormFields({
    required this.labelCtrl,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.areaCtrl,
    required this.streetCtrl,
    required this.buildingCtrl,
    required this.landmarkCtrl,
    required this.instrCtrl,
    required this.onOpenMap,
  });

  final TextEditingController labelCtrl;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController areaCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController buildingCtrl;
  final TextEditingController landmarkCtrl;
  final TextEditingController instrCtrl;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Map preview
        GestureDetector(
          onTap: onOpenMap,
          child: Container(
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.ember.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ember.withOpacity(0.3), width: 1.5),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_rounded, size: 40, color: AppColors.ember),
                  SizedBox(height: 8),
                  Text('Tap to Open Map & Pin Location', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ember, fontSize: 13)),
                  SizedBox(height: 4),
                  Text('Hossana, Ethiopia', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Label
        const _SectionLabel('Address Label'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ['Home', 'Work', 'Friend\'s Place', 'Other'].map((l) =>
            ChoiceChip(
              label: Text(l),
              selected: labelCtrl.text == l,
              onSelected: (_) {
                labelCtrl.text = l;
                (context as Element).markNeedsBuild();
              },
              selectedColor: AppColors.ember,
              labelStyle: TextStyle(
                color: labelCtrl.text == l ? AppColors.primaryTextColor : AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
              backgroundColor: AppColors.cardSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ).toList(),
        ),
        const SizedBox(height: 16),
        // Recipient
        const _SectionLabel('Recipient Name *'),
        TextFormField(
          controller: nameCtrl,
          decoration: yoInput('Full name', hint: 'Yosef Tesfaye'),
          validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        const _SectionLabel('Phone Number *'),
        TextFormField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: yoInput('Phone', hint: '+251 912 345 678'),
          validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        const _SectionLabel('Area / City *'),
        TextFormField(
          controller: areaCtrl,
          decoration: yoInput('Area', hint: 'Hossana'),
          validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        const _SectionLabel('Street / Kebele *'),
        TextFormField(
          controller: streetCtrl,
          decoration: yoInput('Street or Kebele', hint: 'Ketena 05, Near Main Road'),
          validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        const _SectionLabel('Building / House (optional)'),
        TextFormField(
          controller: buildingCtrl,
          decoration: yoInput('Building or house color', hint: 'Blue gate house'),
        ),
        const SizedBox(height: 14),
        const _SectionLabel('Landmark (optional)'),
        TextFormField(
          controller: landmarkCtrl,
          decoration: yoInput('Nearby landmark', hint: 'Next to Medhanialem Church'),
        ),
        const SizedBox(height: 14),
        const _SectionLabel('Delivery Instructions (optional)'),
        TextFormField(
          controller: instrCtrl,
          maxLines: 3,
          decoration: yoInput('Instructions for the rider', hint: 'Call when arriving'),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondaryText)),
    );
  }
}

class _AddressActionBar extends StatelessWidget {
  const _AddressActionBar({required this.onSave, required this.label});
  final VoidCallback onSave;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        boxShadow: [BoxShadow(color: AppColors.primaryText.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: PrimaryButton(label: label, onPressed: onSave),
    );
  }
}
