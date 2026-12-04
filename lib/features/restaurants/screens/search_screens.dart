part of '../../../app/app.dart';

class RestaurantSearchScreen extends StatefulWidget {
  const RestaurantSearchScreen({super.key});

  @override
  State<RestaurantSearchScreen> createState() => _RestaurantSearchScreenState();
}

class _RestaurantSearchScreenState extends State<RestaurantSearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: yoInput(
            'Search',
            hint: 'Search restaurants...',
            prefix: const Icon(Icons.search_rounded),
            suffix: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => _controller.clear(),
            ),
          ),
          onSubmitted: (value) => Navigator.push(
            context,
            AppRoutes.feature(SearchResultsScreen(query: value)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Recent searches',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final name in const [
            'Habesha Kitchen',
            'Buna Bet',
            'Traditional food',
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.history_rounded,
                color: AppColors.secondaryText,
              ),
              title: Text(name),
              trailing: const Icon(Icons.north_west_rounded, size: 18),
              onTap: () => Navigator.push(
                context,
                AppRoutes.feature(SearchResultsScreen(query: name)),
              ),
            ),
          const SizedBox(height: 14),
          const Text(
            'Popular searches',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _SearchChip('Traditional'),
              _SearchChip('Coffee'),
              _SearchChip('Grill'),
              _SearchChip('Fast delivery'),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Restaurant suggestions',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final restaurant in _restaurants.take(4))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.lightOrange,
                child: ClipOval(
                  child: Image.network(
                    restaurant.image,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primaryTextColor,
                    ),
                  ),
                ),
              ),
              title: Text(
                restaurant.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(restaurant.cuisine),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => openRestaurant(context, restaurant),
            ),
        ],
      ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  const _SearchChip(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        AppRoutes.feature(SearchResultsScreen(query: label)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(label),
      ),
    );
  }
}
