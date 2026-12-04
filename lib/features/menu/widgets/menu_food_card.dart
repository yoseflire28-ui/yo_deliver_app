part of '../../../app/app.dart';

class MenuFoodCard extends StatelessWidget {
  const MenuFoodCard({
    super.key,
    required this.food,
    required this.onTap,
    required this.onAdd,
    this.canOrder = true,
  });
  final MenuFood food;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final bool canOrder;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 132,
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: 126,
              child: Image.network(
                food.image,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const ColoredBox(
                        color: AppColors.cardSurface,
                        child: Center(child: FoodDishIllustration(size: 110)),
                      ),
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.cardSurface,
                  child: Center(child: FoodDishIllustration(size: 110)),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            food.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (food.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              food.badge!,
                              style: const TextStyle(
                                color: AppColors.deepOrange,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      food.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                        height: 1.25,
                      ),
                    ),
                    if (!food.available || !canOrder)
                      Text(
                        !food.available
                            ? 'Currently unavailable'
                            : 'Restaurant closed',
                        style: const TextStyle(
                          color: AppColors.secondaryTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          '${food.price} ETB',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepOrange,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: food.available && canOrder
                                ? AppColors.ember
                                : AppColors.border,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            tooltip: 'Add ${food.name} to cart',
                            padding: EdgeInsets.zero,
                            onPressed: food.available && canOrder
                                ? onAdd
                                : null,
                            icon: Icon(
                              Icons.add_rounded,
                              color: food.available && canOrder
                                  ? AppColors.primaryTextColor
                                  : AppColors.mutedText,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
