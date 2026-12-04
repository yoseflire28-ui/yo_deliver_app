const express = require('express');
const pool = require('../db/pool');
const HttpError = require('../errors/http-error');
const { findPublicUser } = require('../auth/user-record');
const { authenticate, requireRoles } = require('../middleware/authenticate');
const {
  createLoginHandler,
  createRefreshHandler,
  revokeSession,
} = require('./auth');
const { createOwnerOrdersRouter } = require('./owner_orders');

const router = express.Router();

router.post('/auth/login', ...createLoginHandler('restaurant_owner'));
router.post('/auth/refresh', ...createRefreshHandler('restaurant_owner'));
router.use(authenticate, requireRoles('restaurant_owner'));
router.post('/auth/logout', revokeSession);

router.get('/profile', async (request, response, next) => {
  try {
    const user = await findPublicUser(pool, request.user.id);
    if (!user || user.accountStatus !== 'active') {
      throw new HttpError(401, 'Authentication has expired.');
    }
    response.json({ user });
  } catch (error) {
    next(error);
  }
});

router.get('/restaurant', async (request, response, next) => {
  try {
    const [restaurants] = await pool.execute(
      `SELECT restaurant_id, owner_user_id, restaurant_name, description,
              phone, email, address_text, logo_url, cover_image_url,
              approval_status, restaurant_status
       FROM restaurants
       WHERE owner_user_id = ?
       ORDER BY restaurant_id`,
      [request.user.id],
    );
    const result = restaurants.map((restaurant) => ({
      id: String(restaurant.restaurant_id),
      ownerId: String(restaurant.owner_user_id),
      name: restaurant.restaurant_name,
      description: restaurant.description,
      phone: restaurant.phone,
      email: restaurant.email,
      address: restaurant.address_text,
      logoUrl: restaurant.logo_url,
      coverImageUrl: restaurant.cover_image_url,
      approvalStatus: restaurant.approval_status,
      status: restaurant.restaurant_status,
    }));
    response.json({ restaurants: result, restaurant: result[0] ?? null });
  } catch (error) {
    next(error);
  }
});

router.use(createOwnerOrdersRouter(pool));

module.exports = router;
