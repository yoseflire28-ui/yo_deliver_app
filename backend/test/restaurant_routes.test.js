const assert = require('node:assert/strict');
const express = require('express');
const test = require('node:test');
const { createRestaurantRouter } = require('../src/routes/restaurants');

async function withServer(database, callback) {
  const app = express();
  app.use('/api/restaurants', createRestaurantRouter(database));
  app.use((error, _request, response, _next) => {
    response.status(500).json({ error: error.message });
  });
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  try {
    await callback(`http://127.0.0.1:${server.address().port}/api/restaurants`);
  } finally {
    await new Promise((resolve, reject) => {
      server.close((error) => (error ? reject(error) : resolve()));
    });
  }
}

function fakeDatabase() {
  const queries = [];
  return {
    queries,
    async execute(sql, params = []) {
      queries.push({ sql, params });
      if (sql.includes('FROM restaurants r')) {
        return [[{
          id: 8,
          name: 'Test Restaurant',
          rating: '4.5',
          reviewCount: '2',
          status: 'open',
        }]];
      }
      if (sql.includes('SELECT r.restaurant_id FROM restaurants r')) {
        return [[{ restaurant_id: 8 }]];
      }
      if (sql.includes('FROM food_categories')) {
        return [[{ id: 3, name: 'Breakfast' }]];
      }
      if (sql.includes('FROM food_items f')) {
        return [[{
          id: 12,
          restaurantId: 8,
          categoryId: 3,
          categoryName: 'Breakfast',
          name: 'Firfir',
          description: null,
          price: '125.50',
          isAvailable: 1,
          preparationMinutes: 10,
          imageUrl: null,
        }]];
      }
      throw new Error('Unexpected query');
    },
  };
}

test('public catalog endpoints return restaurant, category, and food data', async () => {
  const database = fakeDatabase();
  await withServer(database, async (baseUrl) => {
    const restaurantResponse = await fetch(baseUrl);
    assert.equal(restaurantResponse.status, 200);
    const restaurantBody = await restaurantResponse.json();
    assert.equal(restaurantBody.restaurants[0].id, '8');
    assert.equal(restaurantBody.restaurants[0].rating, 4.5);

    const detailResponse = await fetch(`${baseUrl}/8`);
    assert.equal(detailResponse.status, 200);
    assert.equal((await detailResponse.json()).restaurant.id, '8');

    const categoriesResponse = await fetch(`${baseUrl}/8/categories`);
    assert.equal(categoriesResponse.status, 200);
    assert.equal(
      (await categoriesResponse.json()).categories[0].name,
      'Breakfast',
    );

    const foodResponse = await fetch(`${baseUrl}/8/food-items?categoryId=3`);
    assert.equal(foodResponse.status, 200);
    const foodBody = await foodResponse.json();
    assert.equal(foodBody.foodItems[0].id, '12');
    assert.equal(foodBody.foodItems[0].price, 125.5);
    assert.equal(foodBody.foodItems[0].isAvailable, true);
  });

  assert.ok(
    database.queries[0].sql.includes("LOWER(r.address_text) LIKE '%hossana%'"),
  );
  assert.deepEqual(database.queries.at(-1).params, ['8', '3', '3']);
});

test('catalog endpoints reject malformed IDs and hide unavailable restaurants', async () => {
  let queries = 0;
  const database = {
    async execute() {
      queries++;
      return [[]];
    },
  };
  await withServer(database, async (baseUrl) => {
    const invalidResponse = await fetch(`${baseUrl}/not-an-id`);
    assert.equal(invalidResponse.status, 400);
    assert.equal(queries, 0);

    const missingResponse = await fetch(`${baseUrl}/8/categories`);
    assert.equal(missingResponse.status, 404);
    assert.equal(queries, 1);
  });
});
