const assert = require('node:assert/strict');
const test = require('node:test');

process.env.JWT_SECRET =
  'test-only-jwt-secret-with-more-than-thirty-two-bytes';

const {
  createAccessToken,
  createRefreshToken,
  hashRefreshToken,
  verifyAccessToken,
} = require('../src/auth/tokens');
const { loginSchema, parse, registerSchema } = require('../src/auth/validation');

test('access tokens carry a subject, session, and expiry', () => {
  const token = createAccessToken('12', '34', ['customer']);
  const claims = verifyAccessToken(token);

  assert.equal(claims.sub, '12');
  assert.equal(claims.sid, '34');
  assert.deepEqual(claims.roles, ['customer']);
  assert.ok(claims.exp > claims.iat);
});

test('access tokens reject modified signatures', () => {
  const token = createAccessToken('12', '34', ['customer']);
  assert.throws(() => verifyAccessToken(`${token.slice(0, -1)}x`));
});

test('registration normalizes customer fields and rejects malformed phone', () => {
  const input = parse(registerSchema, {
    fullName: '  Hana Tadesse ',
    phone: '+251 912 345 678',
    email: '  HANA@example.com ',
    password: 'a-secure-password',
  });

  assert.equal(input.fullName, 'Hana Tadesse');
  assert.equal(input.phone, '+251912345678');
  assert.equal(input.email, 'hana@example.com');
  assert.equal(
    parse(registerSchema, {
      fullName: 'Hana Tadesse',
      phone: '0912 345 678',
      password: 'a-secure-password',
    }).phone,
    '+251912345678',
  );
  assert.equal(
    parse(registerSchema, {
      fullName: 'Hana Tadesse',
      phone: '251-912-345-678',
      password: 'a-secure-password',
    }).phone,
    '+251912345678',
  );
  assert.throws(
    () => parse(registerSchema, {
      fullName: 'Hana Tadesse',
      phone: '12345',
      password: 'a-secure-password',
    }),
    (error) => error.status === 400,
  );
});

test('login accepts only supported roles and normalizes phone spacing', () => {
  const input = parse(loginSchema, {
    phone: '+251 912 345 678',
    password: 'a-secure-password',
    role: 'restaurant_owner',
  });

  assert.equal(input.phone, '+251912345678');
  assert.equal(input.role, 'restaurant_owner');
  assert.throws(
    () => parse(loginSchema, {
      phone: '+251 912 345 678',
      password: 'a-secure-password',
      role: 'superuser',
    }),
    (error) => error.status === 400,
  );
});

test('refresh tokens are random and stored as one-way hashes', () => {
  const first = createRefreshToken();
  const second = createRefreshToken();

  assert.notEqual(first, second);
  assert.notEqual(hashRefreshToken(first), first);
  assert.match(hashRefreshToken(first), /^[a-f0-9]{64}$/);
});
