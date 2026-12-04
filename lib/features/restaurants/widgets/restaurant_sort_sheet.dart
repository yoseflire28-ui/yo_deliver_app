part of '../../../app/app.dart';

class RestaurantSortSheet extends StatefulWidget {
  const RestaurantSortSheet({
    super.key,
    this.initialSelection = 'Recommended',
    this.onApply,
  });

  final String initialSelection;
  final ValueChanged<String>? onApply;

  @override
  State<RestaurantSortSheet> createState() => _RestaurantSortSheetState();
}

class _RestaurantSortSheetState extends State<RestaurantSortSheet> {
  late String _selected;
  final _options = const [
    'Recommended',
    'Most Popular',
    'Highest Rated',
    'Fastest Delivery',
    'Lowest Delivery Fee',
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sort Restaurants',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _selected,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selected = value);
                }
              },
              child: Column(
                children: [
                  for (final option in _options)
                    RadioListTile<String>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      title: Text(option),
                      value: option,
                      activeColor: AppColors.ember,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Apply',
              onPressed: () {
                widget.onApply?.call(_selected);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
