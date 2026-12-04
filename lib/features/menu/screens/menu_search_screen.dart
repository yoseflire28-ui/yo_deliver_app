part of '../../../app/app.dart';

class MenuSearchScreen extends StatefulWidget {
  const MenuSearchScreen({super.key, required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  State<MenuSearchScreen> createState() => _MenuSearchScreenState();
}

class _MenuSearchScreenState extends State<MenuSearchScreen> {
  final _controller = TextEditingController();
  List<MenuFood> get _results => _controller.text.isEmpty
      ? _menuFoods.take(5).toList()
      : _menuFoods
            .where(
              (f) =>
                  f.name.toLowerCase().contains(_controller.text.toLowerCase()),
            )
            .toList();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          decoration: yoInput(
            'Search',
            hint: 'Search menu items...',
            prefix: const Icon(Icons.search_rounded),
            suffix: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() => _controller.clear()),
            ),
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: _results.isEmpty
          ? NoSearchResultsView(
              query: _controller.text,
              onClear: () {
                _controller.clear();
                setState(() {});
              },
              onSearchSuggestion: (suggestion) {
                _controller.text = suggestion;
                setState(() {});
              },
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              itemCount: _results.length,
              itemBuilder: (_, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MenuFoodCard(
                  food: _results[index],
                  canOrder: widget.restaurant.open,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(
                      FoodDetailsScreen(
                        food: _results[index],
                        restaurant: widget.restaurant,
                      ),
                    ),
                  ),
                  onAdd: () => Navigator.push(
                    context,
                    AppRoutes.feature(
                      FoodCustomizationScreen(
                        food: _results[index],
                        restaurant: widget.restaurant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
      bottomNavigationBar: _innerFlowNavigationBar(context),
    );
  }
}
