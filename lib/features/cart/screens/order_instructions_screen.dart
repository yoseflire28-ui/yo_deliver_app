part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 65 — ORDER INSTRUCTIONS
// ═══════════════════════════════════════════════════════════════════════════════

class OrderInstructionsScreen extends StatefulWidget {
  const OrderInstructionsScreen({super.key});

  @override
  State<OrderInstructionsScreen> createState() => _OrderInstructionsScreenState();
}

class _OrderInstructionsScreenState extends State<OrderInstructionsScreen> {
  final _cart = CartService.instance;
  late final TextEditingController _controller;
  static const int _maxChars = 250;

  static const _chips = [
    'Less spicy',
    'No onions',
    'Extra sauce',
    'Please pack carefully',
    'Call when ready',
    'Well done',
    'Extra injera',
    'No tomato',
    'Separate packaging',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _cart.orderInstructions);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addChip(String chipText) {
    final current = _controller.text.trim();
    if (current.isEmpty) {
      _controller.text = chipText;
    } else if (!current.contains(chipText)) {
      _controller.text = '$current, $chipText';
    }
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    setState(() {});
  }

  void _save() {
    _cart.setOrderInstructions(_controller.text);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order preparation instructions saved.'),
        backgroundColor: AppColors.cardSurface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _maxChars - _controller.text.length;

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
          'Order Instructions',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          Text(
            'Tell the restaurant how you\'d like your order prepared.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.secondaryText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Multi-line Text Input with character counter
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 5,
                  maxLength: _maxChars,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Less spicy, no onions, extra berbere on the side, pack injera separately...',
                    border: InputBorder.none,
                    counterText: '',
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    '$remaining characters remaining',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: remaining < 30 ? AppColors.deepOrange : AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Suggestion Chips
          const Text(
            'Quick Suggestion Chips (Tap to add)',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _chips.map((chip) {
              final isIncluded = _controller.text.contains(chip);
              return ActionChip(
                avatar: isIncluded
                    ? Icon(Icons.check_rounded, size: 16, color: AppColors.primaryTextColor)
                    : const Icon(Icons.add_rounded, size: 16, color: AppColors.ember),
                label: Text(
                  chip,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isIncluded ? AppColors.primaryTextColor : AppColors.primaryText,
                  ),
                ),
                backgroundColor: isIncluded ? AppColors.ember : AppColors.cardSurface,
                side: BorderSide(
                  color: isIncluded ? AppColors.ember : AppColors.border,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                onPressed: () => _addChip(chip),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Guidance Note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.ember.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.ember.withAlpha(40)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.ember, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Note: These instructions are for restaurant food preparation (taste, allergens, cooking). Delivery drop-off notes can be added on the Delivery screen.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.deepOrange,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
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
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _controller.clear();
                    setState(() {});
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondaryText,
                    side: BorderSide(color: AppColors.secondaryText),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Save Instructions',
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
