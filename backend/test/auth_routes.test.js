const assert = require('node:assert/strict');
const test = require('node:test');

process.env.DB_HOST = '127.0.0.1';
process.env.DB_PORT = '4000';
process.env.DB_USER = 'test';
process.env.DB_PASSWORD = 'test';
process.env.DB_NAME = 'test';
process.env.DB_SSL = 'true';
process.env.JWT_ACCESS_SECRET =
  'test-only-jwt-secret-with-more-than-thirty-two-bytes';

const app = require('../src/app');

test('customer registration fails closed without phone verification', async (t) => {
  const server = app.listen(0);
  t.after(
    () =>
      new Promise((resolve, reject) => {
        server.close((error) => (error ? reject(error) : resolve()));
      }),
  );
  await new Promise((resolve) => server.once('listening', resolve));

  const response = await fetch(
    `http://127.0.0.1:${server.address().port}/api/auth/register`,
    {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        fullName: 'Hana Tadesse',
        phone: '+251912345678',
        password: 'a-secure-password',
      }),
    },
  );

  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), {
    error:
      'Customer registration is unavailable until phone verification is configured.',
  });
});
