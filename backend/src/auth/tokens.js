const crypto = require('node:crypto');
const jwt = require('jsonwebtoken');

const issuer = 'yo-deliver-api';
const audience = 'yo-deliver-app';

function getSecret() {
  const secret = process.env.JWT_ACCESS_SECRET;
  if (!secret || Buffer.byteLength(secret, 'utf8') < 32) {
    throw new Error('JWT_ACCESS_SECRET must contain at least 32 bytes.');
  }
  return secret;
}

function assertAccessSecret() {
  getSecret();
}

function createAccessToken(userId, sessionId, roles) {
  return jwt.sign(
    { sid: String(sessionId), roles },
    getSecret(),
    {
      algorithm: 'HS256',
      audience,
      expiresIn: '15m',
      issuer,
      subject: String(userId),
    },
  );
}

function verifyAccessToken(token) {
  return jwt.verify(token, getSecret(), {
    algorithms: ['HS256'],
    audience,
    issuer,
  });
}

function createRefreshToken() {
  return crypto.randomBytes(48).toString('base64url');
}

function hashRefreshToken(token) {
  return crypto.createHash('sha256').update(token).digest('hex');
}

module.exports = {
  assertAccessSecret,
  createAccessToken,
  createRefreshToken,
  hashRefreshToken,
  verifyAccessToken,
};
