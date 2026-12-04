const assert = require('node:assert/strict');
const express = require('express');
const test = require('node:test');
const { createOwnerOrdersRouter } = require('../src/routes/owner_orders');

async function withServer(database, callback) {
  const app = express();
  app.use(express.json());
  app.use('/api/owner', (request, _response, next) => {
    request.user = { id: '23' };
    next();
  });
  app.use('/api/owner', createOwnerOrdersRouter(database));
  app.use((error, _request, response, _next) => {
    response.status(error.status || 500).json({ error: error.message });
  });
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  try {
    await callback(`http://127.0.0.1:${server.address().port}/api/owner`);
  } finally {
    await new Promise((resolve, reject) => {
      server.close((error) => (error ? reject(error) : resolve()));
    });
  }
}

function restaurantRow() {
  return [{
    id: 11,
    name: 'Owner Restaurant',
    approvalStatus: 'approved',
    status: 'open',
  }];
}

test('dashboard returns a complete empty state when the owner has no restaurant', async () => {
  const queries = [];
  const database = {
    async execute(sql, params = []) {
      queries.push({ sql, params });
      return [[]];
    },
  };
  await withServer(database, async (baseUrl) => {
    const response = await fetch(`${baseUrl}/dashboard`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), {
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
    });
  });
  assert.deepEqual(queries[0].params, ['23']);
  assert.match(queries[0].sql, /owner_user_id = \?/);
});

test('orders are returned with items and scoped to the authenticated owner restaurant', async () => {
  const queries = [];
  const database = {
    async execute(sql, params = []) {
      queries.push({ sql, params });
      if (sql.includes('FROM restaurants')) return [restaurantRow()];
      if (sql.includes('FROM orders o')) {
        return [[{
          order_id: 501,
          order_code: 'YD-501',
          order_type: 'delivery',
          order_status: 'pending',
          total_amount: '245.50',
          customer_note: null,
          created_at: new Date('2026-03-01T10:00:00Z'),
          customer_name: 'Customer Name',
          customer_phone: '+251900000000',
          payment_method: 'cash_on_delivery',
          payment_status: 'pending',
        }]];
      }
      if (sql.includes('FROM order_items')) {
        return [[{
          order_item_id: 900,
          order_id: 501,
          food_name_snapshot: 'Firfir',
          quantity: 2,
          unit_price: '100.00',
          line_total: '200.00',
          special_instructions: null,
        }]];
      }
      throw new Error('Unexpected query');
    },
  };

  await withServer(database, async (baseUrl) => {
    const response = await fetch(`${baseUrl}/orders?status=pending`);
    assert.equal(response.status, 200);
    const body = await response.json();
    assert.equal(body.orders.length, 1);
    assert.equal(body.orders[0].id, '501');
    assert.equal(body.orders[0].amount, 245.5);
    assert.equal(body.orders[0].items[0].name, 'Firfir');
    assert.equal(body.orders[0].items[0].total, 200);
  });

  const orderQuery = queries.find((query) => query.sql.includes('FROM orders o'));
  assert.deepEqual(orderQuery.params, ['23', '11', 'pending']);
  assert.match(orderQuery.sql, /WHERE o\.restaurant_id = \?/);
  assert.match(orderQuery.sql, /LIMIT 50 OFFSET 0$/);
});

test('order details do not expose orders belonging to another restaurant', async () => {
  const queries = [];
  const database = {
    async execute(sql, params = []) {
      queries.push({ sql, params });
      if (sql.includes('FROM restaurants')) return [restaurantRow()];
      if (sql.includes('FROM orders o')) return [[]];
      throw new Error('Unexpected query');
    },
  };
  await withServer(database, async (baseUrl) => {
    const response = await fetch(`${baseUrl}/orders/999`);
    assert.equal(response.status, 404);
    assert.deepEqual(await response.json(), { error: 'Order was not found.' });
  });
  const orderQuery = queries.find((query) => query.sql.includes('FROM orders o'));
  assert.deepEqual(orderQuery.params, ['23', '999', '11']);
  assert.match(orderQuery.sql, /o\.order_id = \? AND o\.restaurant_id = \?/);
});

test('order pagination rejects non-numeric and out-of-range values', async () => {
  const database = {
    async execute(sql) {
      if (sql.includes('FROM restaurants')) return [restaurantRow()];
      throw new Error('The orders query should not execute');
    },
  };
  await withServer(database, async (baseUrl) => {
    for (const query of ['limit=0', 'limit=101', 'offset=1%3BDROP%20TABLE']) {
      const response = await fetch(`${baseUrl}/orders?${query}`);
      assert.equal(response.status, 400);
    }
  });
});

test('order status changes and history are committed in one transaction', async () => {
  const statements = [];
  const database = {
    async execute(sql, params = []) {
      statements.push({ sql, params });
      if (sql.includes('FROM restaurants')) return [restaurantRow()];
      throw new Error('Unexpected database query');
    },
    async getConnection() {
      return {
        async beginTransaction() {
          statements.push({ action: 'begin' });
        },
        async execute(sql, params = []) {
          statements.push({ sql, params });
          if (sql.includes('SELECT o.order_id, o.order_type, o.order_status')) {
            return [[{
              order_id: 501,
              order_type: 'delivery',
              order_status: 'pending',
            }]];
          }
          if (sql.includes('UPDATE orders')) return [{ affectedRows: 1 }];
          if (sql.includes('INSERT INTO order_status_history')) {
            return [{ affectedRows: 1 }];
          }
          throw new Error('Unexpected transaction query');
        },
        async commit() {
          statements.push({ action: 'commit' });
        },
        async rollback() {
          statements.push({ action: 'rollback' });
        },
        release() {
          statements.push({ action: 'release' });
        },
      };
    },
  };

  await withServer(database, async (baseUrl) => {
    const response = await fetch(`${baseUrl}/orders/501/status`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status: 'accepted', note: 'Confirmed' }),
    });
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), {
      order: { id: '501', status: 'accepted' },
    });
  });

  assert.deepEqual(
    statements.filter((statement) => statement.action).map((item) => item.action),
    ['begin', 'commit', 'release'],
  );
  const historyInsert = statements.find((item) =>
    item.sql?.includes('INSERT INTO order_status_history'),
  );
  assert.deepEqual(historyInsert.params, ['501', '23', 'pending', 'accepted', 'Confirmed']);
});

test('invalid order transitions are rejected and rolled back', async () => {
  const statements = [];
  const database = {
    async execute(sql) {
      if (sql.includes('FROM restaurants')) return [restaurantRow()];
      throw new Error('Unexpected database query');
    },
    async getConnection() {
      return {
        async beginTransaction() {},
        async execute(sql) {
          statements.push(sql);
          if (sql.includes('SELECT o.order_id, o.order_type, o.order_status')) {
            return [[{
              order_id: 501,
              order_type: 'delivery',
              order_status: 'preparing',
            }]];
          }
          throw new Error('Unexpected transaction query');
        },
        async commit() {
          statements.push('commit');
        },
        async rollback() {
          statements.push('rollback');
        },
        release() {},
      };
    },
  };

  await withServer(database, async (baseUrl) => {
    const response = await fetch(`${baseUrl}/orders/501/status`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status: 'accepted' }),
    });
    assert.equal(response.status, 409);
  });
  assert.equal(statements.some((sql) => sql.includes('UPDATE orders')), false);
  assert.equal(statements.at(-1), 'rollback');
});
