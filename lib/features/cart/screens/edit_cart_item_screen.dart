part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 60 — EDIT CART ITEM
// ═══════════════════════════════════════════════════════════════════════════════

class EditCartItemScreen extends StatefulWidget {
  const EditCartItemScreen({super.key, required this.item});
  final CartItem item;

  @override
  State<EditCartItemScreen> createState() => _EditCartItemScreenState();
}

class _EditCartItemScreenState extends State<EditCartItemScreen> {
  late int _quantity;
  late String _size;
  late String _spice;
  late bool _extraInjera;
  late bool _extraSauce;
  late bool _extraCheese;
  late bool _noOnion;
  late bool _noTomato;
  late final TextEditingController _instructionsController;

  @override
  void initState() {
    super.initState();
    _quantity = widget.item.quantity;
    _size = widget.item.size;
    _spice = widget.item.spiceLevel;
    _extraInjera = widget.item.extraInjera;
    _extraSauce = widget.item.extraSauce;
    _extraCheese = widget.item.extraCheese;
    _noOnion = widget.item.noOnion;
    _noTomato = widget.item.noTomato;
    _instructionsController = TextEditingController(text: widget.item.specialInstructions);
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  int get _addonCost {
    var cost = 0;
    if (_size == 'Large') cost += 50;
    if (_size == 'Small') cost -= 30;
    if (_extraInjera) cost += 30;
    if (_extraSauce) cost += 20;
    if (_extraCheese) cost += 25;
    return cost;
  }

  int get _unitPrice => (widget.item.food.price + _addonCost).clamp(10, 99999);
  int get _lineTotal => _unitPrice * _quantity;

  void _saveChanges() {
    final updated = widget.item.copyWith(
      quantity: _quantity,
      size: _size,
      spiceLevel: _spice,
      extraInjera: _extraInjera,
      extraSauce: _extraSauce,
      extraCheese: _extraCheese,
      noOnion: _noOnion,
      noTomato: _noTomato,
      specialInstructions: _instructionsController.text.trim(),
    );

    CartService.instance.updateItem(widget.item.id, updated);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated "${widget.item.food.name}" in cart.'),
        backgroundColor: AppColors.cardSurface,
      ),
    );
  }

  Widget _buildSizeOption(String label, String priceNote) {
    final selected = _size == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _size = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.ember : AppColors.cardSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.ember : AppColors.border,
            ),
            boxShadow: [
              if (selected)
                BoxShadow(
                  color: AppColors.ember.withAlpha(60),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: selected ? AppColors.primaryTextColor : AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                priceNote,
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? AppColors.lightText : AppColors.secondaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpiceOption(String level, String emoji) {
    final selected = _spice == level;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _spice = level),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.ember : AppColors.cardSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.ember : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 4),
              Text(
                level,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: selected ? AppColors.primaryTextColor : AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value ? AppColors.ember : AppColors.border,
        ),
      ),
      child: CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
        ),
        activeColor: AppColors.ember,
        value: value,
        onChanged: onChanged,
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
        leading: BackButton(
          color: AppColors.primaryText,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Cart Item',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          // Food Item Banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    widget.item.food.image,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 64,
                      height: 64,
                      color: AppColors.lightOrange,
                      child: Icon(Icons.restaurant_rounded, color: AppColors.primaryTextColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.food.name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.item.food.category,
                        style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Base: ${widget.item.food.price} ETB',
                        style: const TextStyle(color: AppColors.ember, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Portion / Size Selection
          const Text(
            'Change Portion / Size',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildSizeOption('Small', '−30 ETB'),
              _buildSizeOption('Regular', 'Included'),
              _buildSizeOption('Large', '+50 ETB'),
            ],
          ),
          const SizedBox(height: 18),

          // Spice Level Selection
          const Text(
            'Spice Level Preference',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildSpiceOption('Mild', '🟡'),
              _buildSpiceOption('Medium', '🟠'),
              _buildSpiceOption('Spicy', '🔴'),
            ],
          ),
          const SizedBox(height: 18),

          // Extra Add-ons
          const Text(
            'Add Extras',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          _buildCheckboxTile(
            title: 'Extra Injera',
            subtitle: '+30 ETB per serving',
            value: _extraInjera,
            onChanged: (v) => setState(() => _extraInjera = v ?? false),
          ),
          _buildCheckboxTile(
            title: 'Extra Awaze / Sauce',
            subtitle: '+20 ETB per serving',
            value: _extraSauce,
            onChanged: (v) => setState(() => _extraSauce = v ?? false),
          ),
          _buildCheckboxTile(
            title: 'Extra Cheese',
            subtitle: '+25 ETB per serving',
            value: _extraCheese,
            onChanged: (v) => setState(() => _extraCheese = v ?? false),
          ),
          const SizedBox(height: 14),

          // Ingredient Exclusions
          const Text(
            'Remove Ingredients',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          _buildCheckboxTile(
            title: 'No Onions',
            subtitle: 'Prepared without chopped onions',
            value: _noOnion,
            onChanged: (v) => setState(() => _noOnion = v ?? false),
          ),
          _buildCheckboxTile(
            title: 'No Tomato',
            subtitle: 'Prepared without fresh tomatoes',
            value: _noTomato,
            onChanged: (v) => setState(() => _noTomato = v ?? false),
          ),
          const SizedBox(height: 14),

          // Special Preferences Text
          const Text(
            'Special Note / Instructions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _instructionsController,
            maxLines: 2,
            maxLength: 150,
            decoration: yoInput(
              'Kitchen note',
              hint: 'e.g. Well done, extra crispy, sauce on the side...',
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            boxShadow: [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Quantity Bar + Price Display
              Row(
                children: [
                  // Quantity Decrement
                  _EditQtyBtn(
                    icon: Icons.remove_rounded,
                    onTap: () {
                      if (_quantity > 1) {
                        setState(() => _quantity--);
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                  ),
                  // Quantity Increment
                  _EditQtyBtn(
                    icon: Icons.add_rounded,
                    onTap: () => setState(() => _quantity++),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$_unitPrice ETB / unit',
                        style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      ),
                      Text(
                        '$_lineTotal ETB',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ember,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.secondaryText,
                        side: BorderSide(color: AppColors.secondaryText),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: 'Update Cart',
                      onPressed: _saveChanges,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditQtyBtn extends StatelessWidget {
  const _EditQtyBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.primaryText),
      ),
    );
  }
}
