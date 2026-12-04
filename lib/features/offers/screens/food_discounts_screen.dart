part of '../../../app/app.dart';

class FoodDiscountsScreen extends StatelessWidget {
  const FoodDiscountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Discounts'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Save on selected menu favorites. Tap an item to see its details.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),
          for (final discount in _discountedFoods)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: DiscountedFoodCard(
                discount: discount,
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(
                    FoodDetailsScreen(
                      food: discount.food,
                      restaurant: discount.restaurant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
