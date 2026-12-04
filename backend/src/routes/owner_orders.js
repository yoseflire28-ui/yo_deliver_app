const express = require('express');
const pool = require('../db/pool');
const HttpError = require('../errors/http-error');

const validStatuses = new Set([
  'pending',
  'accepted',
  'rejected',
  'preparing',
  'ready',
  'picked_up',
  'served',
  'delivered',
  'collected',
  'cancelled',
]);

function isValidId(value) {
  return /^\d{1,20}$/.test(value);
}

function emptyDashboard() {
  return {
    restaurant: null,
    stats: {
      totalOrders: 0,
      pendingOrders: 0,
      activeOrders: 0,
      completedOrders: 0,
      foodItems: 0,
      todayRevenue: 0,
      weekRevenue: 0,
      monthRevenue: 0,
    },
    popularFood: [],
    salesTrend: [],
  };
}

async function findOwnedRestaurant(database, ownerId) {
  const [restaurants] = await database.execute(
    `SELECT restaurant_id AS id, restaurant_name AS name,
            approval_status AS approvalStatus,
            restaurant_status AS status
     FROM restaurants
     WHERE owner_user_id = ?
     ORDER BY restaurant_id
     LIMIT 1`,
    [ownerId],
  );
  return restaurants[0] ?? null;
}

function parseOrder(order, items = []) {
  return {
    id: String(order.order_id),
    orderCode: order.order_code,
    customerName: order.customer_name || 'Customer',
    phone: order.customer_phone || '',
    amount: Number(order.total_amount),
    createdAt: order.created_at,
    status: order.order_status,
    type: order.order_type,
    items: items.map((item) => ({
      id: String(item.order_item_id),
      name: item.food_name_snapshot,
      quantity: Number(item.quantity),
      unitPrice: Number(item.unit_price),
      total: Number(item.line_total),
      specialInstructions: item.special_instructions,
    })),
    paymentMethod: order.payment_method,
    paymentStatus: order.payment_status,
    customerNote: order.customer_note ?? null,
  };
}

async function attachItems(database, orders) {
  if (orders.length === 0) return [];
  const ids = orders.map((order) => String(order.order_id));
  const placeholders = ids.map(() => '?').join(', ');
  const [items] = await database.execute(
    `SELECT order_item_id, order_id, food_name_snapshot, quantity,
            unit_price, line_total, special_instructions
     FROM order_items
     WHERE order_id IN (${placeholders})
     ORDER BY order_item_id`,
    ids,
  );
  const itemsByOrder = new Map();
  for (const item of items) {
    const key = String(item.order_id);
    const orderItems = itemsByOrder.get(key) ?? [];
    orderItems.push(item);
    itemsByOrder.set(key, orderItems);
  }
  return orders.map((order) =>
    parseOrder(order, itemsByOrder.get(String(order.order_id)) ?? []),
  );
}

function canTransition(orderType, from, to) {
  const nextStatuses = {
    pending: ['accepted', 'rejected', 'cancelled'],
    accepted: ['preparing', 'cancelled'],
    preparing: ['ready', 'cancelled'],
    ready: ['cancelled'],
    picked_up: [],
    served: [],
    delivered: [],
    collected: [],
    rejected: [],
    cancelled: [],
  };
  if (from === 'ready') {
    const completedStatus =
      orderType === 'delivery'
        ? 'delivered'
        : orderType === 'dine_in'
          ? 'served'
          : 'collected';
    nextStatuses.ready.push(completedStatus);
  }
  return nextStatuses[from]?.includes(to) ?? false;
}

function createOwnerOrdersRouter(database = pool) {
  const router = express.Router();

  router.get('/dashboard', async (request, response, next) => {
    try {
      const restaurant = await findOwnedRestaurant(database, request.user.id);
      if (!restaurant) {
        return response.json(emptyDashboard());
      }

      const restaurantId = String(restaurant.id);
      const [orderRows] = await database.execute(
        `SELECT COUNT(*) AS totalOrders,
                COALESCE(SUM(order_status = 'pending'), 0) AS pendingOrders,
                COALESCE(SUM(order_status IN
                  ('accepted', 'preparing', 'ready', 'picked_up')), 0) AS activeOrders,
                COALESCE(SUM(order_status IN
                  ('served', 'delivered', 'collected')), 0) AS completedOrders
         FROM orders
         WHERE restaurant_id = ?`,
        [restaurantId],
      );
      const [foodRows] = await database.execute(
        `SELECT COUNT(*) AS foodItems
         FROM food_items
         WHERE restaurant_id = ?`,
        [restaurantId],
      );
      const [salesRows] = await database.execute(
        `SELECT
           COALESCE(SUM(CASE WHEN DATE(p.paid_at) = UTC_DATE()
             THEN p.amount ELSE 0 END), 0) AS todayRevenue,
           COALESCE(SUM(CASE WHEN p.paid_at >=
             DATE_SUB(UTC_DATE(), INTERVAL 6 DAY)
             THEN p.amount ELSE 0 END), 0) AS weekRevenue,
           COALESCE(SUM(CASE WHEN YEAR(p.paid_at) = YEAR(UTC_DATE())
             AND MONTH(p.paid_at) = MONTH(UTC_DATE())
             THEN p.amount ELSE 0 END), 0) AS monthRevenue
         FROM orders o
         JOIN payments p ON p.order_id = o.order_id
         WHERE o.restaurant_id = ?
           AND o.order_status IN ('served', 'delivered', 'collected')
           AND p.payment_status = 'paid'`,
        [restaurantId],
      );
      const [popularRows] = await database.execute(
        `SELECT oi.food_name_snapshot AS food,
                SUM(oi.quantity) AS quantity,
                SUM(oi.line_total) AS revenue
         FROM order_items oi
         JOIN orders o ON o.order_id = oi.order_id
         WHERE o.restaurant_id = ?
           AND o.order_status IN ('served', 'delivered', 'collected')
           AND o.payment_status NOT IN ('refunded', 'partially_refunded')
         GROUP BY oi.food_item_id, oi.food_name_snapshot
         ORDER BY quantity DESC, revenue DESC
         LIMIT 5`,
        [restaurantId],
      );
      const [trendRows] = await database.execute(
        `SELECT DATE(p.paid_at) AS salesDate, SUM(p.amount) AS revenue
         FROM orders o
         JOIN payments p ON p.order_id = o.order_id
         WHERE o.restaurant_id = ?
           AND o.order_status IN ('served', 'delivered', 'collected')
           AND p.payment_status = 'paid'
           AND p.paid_at >= DATE_SUB(UTC_DATE(), INTERVAL 6 DAY)
         GROUP BY DATE(p.paid_at)
         ORDER BY salesDate`,
        [restaurantId],
      );
      const stats = orderRows[0] ?? {};
      const foodCount = foodRows[0] ?? {};
      const sales = salesRows[0] ?? {};
      response.json({
        restaurant: {
          id: restaurantId,
          name: restaurant.name,
          approvalStatus: restaurant.approvalStatus,
          status: restaurant.status,
        },
        stats: {
          totalOrders: Number(stats.totalOrders ?? 0),
          pendingOrders: Number(stats.pendingOrders ?? 0),
          activeOrders: Number(stats.activeOrders ?? 0),
          completedOrders: Number(stats.completedOrders ?? 0),
          foodItems: Number(foodCount.foodItems ?? 0),
          todayRevenue: Number(sales.todayRevenue ?? 0),
          weekRevenue: Number(sales.weekRevenue ?? 0),
          monthRevenue: Number(sales.monthRevenue ?? 0),
        },
        popularFood: popularRows.map((item) => ({
          food: item.food,
          quantity: Number(item.quantity),
          revenue: Number(item.revenue),
        })),
        salesTrend: trendRows.map((item) => ({
          date: item.salesDate,
          revenue: Number(item.revenue),
        })),
      });
    } catch (error) {
      return next(error);
    }
  });

  router.get('/orders', async (request, response, next) => {
    try {
      const status = request.query.status;
      if (status !== undefined && !validStatuses.has(status)) {
        throw new HttpError(400, 'Order status is invalid.');
      }
      const limit = request.query.limit === undefined
        ? 50
        : Number(request.query.limit);
      const offset = request.query.offset === undefined
        ? 0
        : Number(request.query.offset);
      if (
        !Number.isInteger(limit) ||
        limit < 1 ||
        limit > 100 ||
        !Number.isInteger(offset) ||
        offset < 0 ||
        offset > 1000000
      ) {
        throw new HttpError(400, 'Order pagination is invalid.');
      }

      const restaurant = await findOwnedRestaurant(database, request.user.id);
      if (!restaurant) {
        return response.json({ orders: [], limit, offset });
      }

      const values = [request.user.id, String(restaurant.id)];
      const statusClause = status === undefined
        ? ''
        : 'AND o.order_status = ?';
      if (status !== undefined) values.push(status);
      const [orders] = await database.execute(
        `SELECT o.order_id, o.order_code, o.order_type, o.order_status,
                o.total_amount, o.customer_note, o.created_at,
                u.full_name AS customer_name, u.phone AS customer_phone,
                (SELECT p.payment_method
                 FROM payments p
                 WHERE p.order_id = o.order_id
                 ORDER BY p.created_at DESC, p.payment_id DESC
                 LIMIT 1) AS payment_method,
                (SELECT p.payment_status
                 FROM payments p
                 WHERE p.order_id = o.order_id
                 ORDER BY p.created_at DESC, p.payment_id DESC
                 LIMIT 1) AS payment_status
         FROM orders o
         JOIN restaurants r ON r.restaurant_id = o.restaurant_id
           AND r.owner_user_id = ?
         LEFT JOIN users u ON u.user_id = o.customer_user_id
         WHERE o.restaurant_id = ? ${statusClause}
         ORDER BY o.created_at DESC, o.order_id DESC
         LIMIT ${limit} OFFSET ${offset}`,
        values,
      );
      response.json({
        orders: await attachItems(database, orders),
        limit,
        offset,
      });
    } catch (error) {
      return next(error);
    }
  });

  router.get('/orders/:id', async (request, response, next) => {
    try {
      if (!isValidId(request.params.id)) {
        throw new HttpError(400, 'Order ID is invalid.');
      }
      const restaurant = await findOwnedRestaurant(database, request.user.id);
      if (!restaurant) {
        throw new HttpError(404, 'Order was not found.');
      }
      const [orders] = await database.execute(
        `SELECT o.order_id, o.order_code, o.order_type, o.order_status,
                o.total_amount, o.customer_note, o.created_at,
                u.full_name AS customer_name, u.phone AS customer_phone,
                (SELECT p.payment_method
                 FROM payments p
                 WHERE p.order_id = o.order_id
                 ORDER BY p.created_at DESC, p.payment_id DESC
                 LIMIT 1) AS payment_method,
                (SELECT p.payment_status
                 FROM payments p
                 WHERE p.order_id = o.order_id
                 ORDER BY p.created_at DESC, p.payment_id DESC
                 LIMIT 1) AS payment_status
         FROM orders o
         JOIN restaurants r ON r.restaurant_id = o.restaurant_id
           AND r.owner_user_id = ?
         LEFT JOIN users u ON u.user_id = o.customer_user_id
         WHERE o.order_id = ? AND o.restaurant_id = ?
         LIMIT 1`,
        [request.user.id, request.params.id, String(restaurant.id)],
      );
      if (orders.length === 0) {
        throw new HttpError(404, 'Order was not found.');
      }
      const [history] = await database.execute(
        `SELECT old_status, new_status, note, changed_at
         FROM order_status_history
         WHERE order_id = ?
         ORDER BY changed_at, order_status_history_id`,
        [request.params.id],
      );
      const [result] = await attachItems(database, orders);
      response.json({
        order: {
          ...result,
          statusHistory: history.map((entry) => ({
            oldStatus: entry.old_status,
            newStatus: entry.new_status,
            note: entry.note,
            changedAt: entry.changed_at,
          })),
        },
      });
    } catch (error) {
      return next(error);
    }
  });

  router.patch('/orders/:id/status', async (request, response, next) => {
    let connection;
    let transactionStarted = false;
    try {
      if (!isValidId(request.params.id)) {
        throw new HttpError(400, 'Order ID is invalid.');
      }
      const { status, note } = request.body ?? {};
      if (
        typeof status !== 'string' ||
        !validStatuses.has(status)
      ) {
        throw new HttpError(400, 'Order status update is invalid.');
      }
      if (
        note !== undefined &&
        (typeof note !== 'string' || note.length > 500)
      ) {
        throw new HttpError(400, 'Order status note is invalid.');
      }

      const restaurant = await findOwnedRestaurant(database, request.user.id);
      if (!restaurant) {
        throw new HttpError(404, 'Order was not found.');
      }

      connection = await database.getConnection();
      await connection.beginTransaction();
      transactionStarted = true;
      const [orders] = await connection.execute(
        `SELECT o.order_id, o.order_type, o.order_status
         FROM orders o
         JOIN restaurants r ON r.restaurant_id = o.restaurant_id
           AND r.owner_user_id = ?
         WHERE o.order_id = ? AND o.restaurant_id = ?
         FOR UPDATE`,
        [request.user.id, request.params.id, String(restaurant.id)],
      );
      const order = orders[0];
      if (!order) {
        throw new HttpError(404, 'Order was not found.');
      }
      if (!canTransition(order.order_type, order.order_status, status)) {
        throw new HttpError(
          409,
          `Order cannot move from ${order.order_status} to ${status}.`,
        );
      }

      await connection.execute(
        `UPDATE orders
         SET order_status = ?, updated_at = UTC_TIMESTAMP()
         WHERE order_id = ? AND restaurant_id = ?`,
        [status, request.params.id, String(restaurant.id)],
      );
      await connection.execute(
        `INSERT INTO order_status_history
           (order_id, changed_by_user_id, old_status, new_status, note)
         VALUES (?, ?, ?, ?, ?)`,
        [
          request.params.id,
          request.user.id,
          order.order_status,
          status,
          note?.trim() || null,
        ],
      );
      await connection.commit();
      transactionStarted = false;
      response.json({
        order: {
          id: String(order.order_id),
          status,
        },
      });
    } catch (error) {
      if (connection && transactionStarted) {
        await connection.rollback();
      }
      return next(error);
    } finally {
      if (connection) connection.release();
    }
  });

  return router;
}

module.exports = { createOwnerOrdersRouter };
