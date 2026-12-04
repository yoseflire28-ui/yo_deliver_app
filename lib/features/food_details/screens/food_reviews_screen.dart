part of '../../../app/app.dart';

class FoodReviewsScreen extends StatelessWidget {
  const FoodReviewsScreen({super.key, required this.food});
  final MenuFood food;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('${food.name} reviews'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.rating, size: 34),
              const SizedBox(width: 8),
              Text(
                '${food.rating}',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                ' / 5',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final review in const [
            ('Fresh and delicious', 'Mekdes A.', 'Nov 18'),
            ('Perfect portion and great flavor', 'Samuel T.', 'Nov 15'),
            ('Well prepared and delivered hot', 'Hanna K.', 'Nov 12'),
          ])
            Container(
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
                        child: Icon(
                          Icons.person_rounded,
                          color: AppColors.primaryTextColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          review.$2,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        review.$3,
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
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 16,
                      ),
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 16,
                      ),
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 16,
                      ),
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 16,
                      ),
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(review.$1),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: _innerFlowNavigationBar(context),
    );
  }
}
