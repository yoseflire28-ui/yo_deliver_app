part of '../../../app/app.dart';

class RestaurantFilterSelection {
  const RestaurantFilterSelection({
    this.minimumRating = 0,
    this.fee = 'Any',
    this.deliveryTime = 'Any',
    this.openNow = false,
  });

  final double minimumRating;
  final String fee;
  final String deliveryTime;
  final bool openNow;
}

class RestaurantFilterSheet extends StatefulWidget {
  const RestaurantFilterSheet({super.key, this.initialSelection, this.onApply});

  final RestaurantFilterSelection? initialSelection;
  final ValueChanged<RestaurantFilterSelection>? onApply;

  @override
  State<RestaurantFilterSheet> createState() => _RestaurantFilterSheetState();
}

class _RestaurantFilterSheetState extends State<RestaurantFilterSheet> {
  late double _rating;
  late String _fee;
  late String _time;
  late bool _openNow;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSelection;
    _rating = initial == null || initial.minimumRating < 3
        ? 4
        : initial.minimumRating;
    _fee = initial?.fee ?? 'Any';
    _time = initial?.deliveryTime ?? 'Any';
    _openNow = initial?.openNow ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
              'Filter Restaurants',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            const Text(
              'Minimum rating',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            Slider(
              value: _rating,
              min: 3,
              max: 5,
              divisions: 4,
              label: _rating.toStringAsFixed(1),
              activeColor: AppColors.ember,
              onChanged: (value) => setState(() => _rating = value),
            ),
            const Text(
              'Delivery fee',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Any', 'Free', 'Under 30 ETB']
                  .map(
                    (value) => ChoiceChip(
                      label: Text(value),
                      selected: _fee == value,
                      selectedColor: AppColors.lightOrange,
                      onSelected: (_) => setState(() => _fee = value),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            const Text(
              'Delivery time',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Any', 'Under 30 min', 'Under 45 min']
                  .map(
                    (value) => ChoiceChip(
                      label: Text(value),
                      selected: _time == value,
                      selectedColor: AppColors.lightOrange,
                      onSelected: (_) => setState(() => _time = value),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              title: const Text(
                'Open now',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              activeThumbColor: AppColors.ember,
              value: _openNow,
              onChanged: (value) => setState(() => _openNow = value),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Clear all',
                    onPressed: () => setState(() {
                      _rating = 4;
                      _fee = 'Any';
                      _time = 'Any';
                      _openNow = false;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: 'Apply filters',
                    onPressed: () {
                      final selection = RestaurantFilterSelection(
                        minimumRating: _rating,
                        fee: _fee,
                        deliveryTime: _time,
                        openNow: _openNow,
                      );
                      final onApply = widget.onApply;
                      if (onApply != null) {
                        onApply(selection);
                        Navigator.pop(context);
                      } else {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          AppRoutes.feature(
                            const RestaurantListScreen(
                              title: 'Filtered Restaurants',
                              subtitle: 'Results matching your filters',
                              restaurants: _restaurants,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
