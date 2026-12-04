part of '../../../app/app.dart';

class RestaurantFavoritesScreen extends StatefulWidget {
  const RestaurantFavoritesScreen({super.key, required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  State<RestaurantFavoritesScreen> createState() =>
      _RestaurantFavoritesScreenState();
}

class _RestaurantFavoritesScreenState extends State<RestaurantFavoritesScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Favorite restaurant'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.restaurant.image,
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: AppColors.lightOrange,
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: AppColors.primaryTextColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.restaurant.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          widget.restaurant.cuisine,
                          style: TextStyle(
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: IconButton(
                iconSize: 72,
                icon: Icon(
                  _saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: AppColors.ember,
                ),
                onPressed: () {
                  setState(() => _saved = !_saved);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _saved
                            ? 'Restaurant saved to favorites'
                            : 'Restaurant removed from favorites',
                      ),
                      backgroundColor: AppColors.cardSurface,
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            if (!_saved)
              Text(
                'Sign in to save restaurants and sync them across devices.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaryText),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _innerFlowNavigationBar(context),
    );
  }
}
