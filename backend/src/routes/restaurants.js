const express = require('express');
const pool = require('../db/pool');

function isValidId(value) {
  return /^\d{1,20}$/.test(value);
}

function publicRestaurantQuery(whereClause) {
  return `SELECT r.restaurant_id AS id,
                 r.restaurant_name AS name,
                 r.description,
                 r.phone,
                 r.email,
                 r.address_text AS address,
                 r.logo_url AS logoUrl,
                 r.cover_image_url AS coverImageUrl,
                 r.approval_status AS approvalStatus,
                 r.restaurant_status AS status,
                 COALESCE(review_summary.average_rating, 0) AS rating,
                 COALESCE(review_summary.review_count, 0) AS reviewCount
          FROM restaurants r
          LEFT JOIN (
            SELECT restaurant_id,
                   AVG(rating) AS average_rating,
                   COUNT(*) AS review_count
            FROM restaurant_reviews
            GROUP BY restaurant_id
          ) review_summary ON review_summary.restaurant_id = r.restaurant_id
          WHERE ${whereClause}`;
}

const publicRestaurantPredicate = `r.approval_status = 'approved'
  AND COALESCE(r.restaurant_status, 'closed') <> 'suspended'
  AND LOWER(r.address_text) LIKE '%hossana%'`;

function createRestaurantRouter(database = pool) {
  const router = express.Router();

  router.get('/', async (_request, response, next) => {
    try {
      const [restaurants] = await database.execute(
        `${publicRestaurantQuery(publicRestaurantPredicate)}
         ORDER BY r.restaurant_name`,
      );
      response.json({
        restaurants: restaurants.map((restaurant) => ({
          ...restaurant,
          id: String(restaurant.id),
          rating: Number(restaurant.rating),
          reviewCount: Number(restaurant.reviewCount),
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  router.get('/:id', async (request, response, next) => {
    try {
      if (!isValidId(request.params.id)) {
        return response.status(400).json({ error: 'Restaurant ID is invalid.' });
      }
      const [restaurants] = await database.execute(
        `${publicRestaurantQuery(`${publicRestaurantPredicate}
          AND r.restaurant_id = ?`)}
         LIMIT 1`,
        [request.params.id],
      );
      if (restaurants.length === 0) {
        return response.status(404).json({ error: 'Restaurant was not found.' });
      }
      const restaurant = restaurants[0];
      response.json({
        restaurant: {
          ...restaurant,
          id: String(restaurant.id),
          rating: Number(restaurant.rating),
          reviewCount: Number(restaurant.reviewCount),
        },
      });
    } catch (error) {
      next(error);
    }
  });

  router.get('/:id/categories', async (request, response, next) => {
    try {
      if (!isValidId(request.params.id)) {
        return response.status(400).json({ error: 'Restaurant ID is invalid.' });
      }
      const [restaurants] = await database.execute(
        `SELECT r.restaurant_id FROM restaurants r
         WHERE r.restaurant_id = ? AND ${publicRestaurantPredicate}`,
        [request.params.id],
      );
      if (restaurants.length === 0) {
        return response.status(404).json({ error: 'Restaurant was not found.' });
      }
      const [categories] = await database.execute(
        `SELECT category_id AS id, category_name AS name, description,
                display_order AS displayOrder
         FROM food_categories
         WHERE (restaurant_id = ? OR restaurant_id IS NULL)
           AND is_active = 1
         ORDER BY display_order, category_name`,
        [request.params.id],
      );
      response.json({
        categories: categories.map((category) => ({
          ...category,
          id: String(category.id),
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  router.get('/:id/food-items', async (request, response, next) => {
    try {
      if (!isValidId(request.params.id)) {
        return response.status(400).json({ error: 'Restaurant ID is invalid.' });
      }
      const categoryId = request.query.categoryId;
      if (
        categoryId !== undefined &&
        (typeof categoryId !== 'string' || !isValidId(categoryId))
      ) {
        return response.status(400).json({ error: 'Category ID is invalid.' });
      }
      const [restaurants] = await database.execute(
        `SELECT r.restaurant_id FROM restaurants r
         WHERE r.restaurant_id = ? AND ${publicRestaurantPredicate}`,
        [request.params.id],
      );
      if (restaurants.length === 0) {
        return response.status(404).json({ error: 'Restaurant was not found.' });
      }
      const [items] = await database.execute(
        `SELECT f.food_item_id AS id,
                f.restaurant_id AS restaurantId,
                f.category_id AS categoryId,
                c.category_name AS categoryName,
                f.food_name AS name,
                f.description,
                f.price,
                f.is_available AS isAvailable,
                f.preparation_minutes AS preparationMinutes,
                (SELECT i.image_url
                 FROM food_item_images i
                 WHERE i.food_item_id = f.food_item_id
                 ORDER BY i.display_order, i.image_id
                 LIMIT 1) AS imageUrl
         FROM food_items f
         LEFT JOIN food_categories c ON c.category_id = f.category_id
           AND (c.restaurant_id = f.restaurant_id OR c.restaurant_id IS NULL)
         WHERE f.restaurant_id = ?
           AND (? IS NULL OR f.category_id = ?)
           AND (f.category_id IS NULL OR c.category_id IS NOT NULL)
           AND (c.category_id IS NULL OR c.is_active = 1)
         ORDER BY c.display_order, f.food_name`,
        [request.params.id, categoryId ?? null, categoryId ?? null],
      );
      response.json({
        foodItems: items.map((item) => ({
          ...item,
          id: String(item.id),
          restaurantId: String(item.restaurantId),
          categoryId: item.categoryId === null ? null : String(item.categoryId),
          price: Number(item.price),
          isAvailable: Number(item.isAvailable) === 1,
          preparationMinutes:
            item.preparationMinutes === null
              ? null
              : Number(item.preparationMinutes),
        })),
      });
    } catch (error) {
      next(error);
    }
  });

  return router;
}

module.exports = { createRestaurantRouter };
