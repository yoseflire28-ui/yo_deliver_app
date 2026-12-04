const assert = require('node:assert/strict');
const test = require('node:test');
const bcrypt = require('bcryptjs');
const express = require('express');
const { createUsersRouter } = require('../src/routes/users');

function createTestApp(database) {
  const app = express();
  app.use(express.json());
  app.use(
    '/api/users',
    createUsersRouter({
      database,
      authenticateMiddleware: (request, _response, next) => {
        request.user = { id: '12', sessionId: '34', roles: ['customer'] };
        next();
      },
    }),
  );
  app.use((error, _request, response, _next) => {
    response.status(error.status || 500).json({ error: error.message });
  });
  return app;
}

function createDatabase(passwordHash) {
  const state = { passwordHash, userUpdates: 0, sessionRevocations: 0 };
  const connection = {
    async beginTransaction() {},
    async commit() {},
    async rollback() {},
    release() {},
    async execute(sql, values) {
      if (sql.includes('SELECT password_hash')) {
        return [[{ password_hash: state.passwordHash, account_status: 'active' }]];
      }
      if (sql.includes('UPDATE users')) {
        state.passwordHash = values[0];
        state.userUpdates += 1;
        return [{ affectedRows: 1 }];
      }
      if (sql.includes('UPDATE user_sessions')) {
        state.sessionRevocations += 1;
        assert.deepEqual(values, ['12', '34']);
        return [{ affectedRows: 1 }];
      }
      throw new Error('Unexpected SQL in password-change test.');
    },
  };
  return {
    state,
    async getConnection() {
      return connection;
    },
  };
}

async function requestPasswordChange(database, payload, t) {
  const server = createTestApp(database).listen(0);
  t.after(
    () =>
      new Promise((resolve, reject) => {
        server.close((error) => (error ? reject(error) : resolve()));
      }),
  );
  await new Promise((resolve) => server.once('listening', resolve));
  return fetch(`http://127.0.0.1:${server.address().port}/api/users/me/password`, {
    method: 'PATCH',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(payload),
  });
}

test('authenticated password change updates the hash and revokes other sessions', async (t) => {
  const database = createDatabase(await bcrypt.hash('old-password', 4));
  const response = await requestPasswordChange(
    database,
    {
      currentPassword: 'old-password',
      newPassword: 'new-secure-password',
    },
    t,
  );

  assert.equal(response.status, 204);
  assert.equal(database.state.userUpdates, 1);
  assert.equal(database.state.sessionRevocations, 1);
  assert.equal(
    await bcrypt.compare('new-secure-password', database.state.passwordHash),
    true,
  );
});

test('password change rejects an incorrect current password without updating data', async (t) => {
  const database = createDatabase(await bcrypt.hash('old-password', 4));
  const response = await requestPasswordChange(
    database,
    {
      currentPassword: 'wrong-password',
      newPassword: 'new-secure-password',
    },
    t,
  );

  assert.equal(response.status, 401);
  assert.equal(database.state.userUpdates, 0);
  assert.equal(database.state.sessionRevocations, 0);
});
