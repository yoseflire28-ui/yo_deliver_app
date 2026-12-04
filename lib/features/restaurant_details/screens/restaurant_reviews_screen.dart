part of '../../../app/app.dart';

class RestaurantReviewsScreen extends StatelessWidget {
  const RestaurantReviewsScreen({super.key, required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Restaurant reviews'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Text(
                  '${restaurant.rating}',
                  style: TextStyle(
                    color: AppColors.primaryTextColor,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: AppColors.rating,
                            size: 18,
                          ),
                          Icon(
                            Icons.star_rounded,
                            color: AppColors.rating,
                            size: 18,
                          ),
                          Icon(
                            Icons.star_rounded,
                            color: AppColors.rating,
                            size: 18,
                          ),
                          Icon(
                            Icons.star_rounded,
                            color: AppColors.rating,
                            size: 18,
                          ),
                          Icon(
                            Icons.star_rounded,
                            color: AppColors.rating,
                            size: 18,
                          ),
                        ],
                      ),
                      Text(
                        '${restaurant.reviews} customer reviews',
                        style: const TextStyle(color: AppColors.lightText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _RestaurantReviewTile(
            text: 'The food arrived warm and the injera was fresh.',
            name: 'Liya M.',
            date: 'Nov 20',
          ),
          const _RestaurantReviewTile(
            text: 'Excellent service and generous portions.',
            name: 'Daniel A.',
            date: 'Nov 17',
          ),
          const _RestaurantReviewTile(
            text: 'One of my favorite traditional restaurants.',
            name: 'Sara K.',
            date: 'Nov 13',
          ),
        ],
      ),
    );
  }
}

class _RestaurantReviewTile extends StatelessWidget {
  const _RestaurantReviewTile({
    required this.text,
    required this.name,
    required this.date,
  });

  final String text;
  final String name;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.lightOrange,
                child: Icon(Icons.person_rounded, color: AppColors.primaryTextColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                date,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.star_rounded, color: AppColors.rating, size: 16),
              Icon(Icons.star_rounded, color: AppColors.rating, size: 16),
              Icon(Icons.star_rounded, color: AppColors.rating, size: 16),
              Icon(Icons.star_rounded, color: AppColors.rating, size: 16),
              Icon(Icons.star_rounded, color: AppColors.rating, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(text),
        ],
      ),
    );
  }
}
