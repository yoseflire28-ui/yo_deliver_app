const bcrypt = require('bcryptjs');
const express = require('express');
const rateLimit = require('express-rate-limit');
const pool = require('../db/pool');
const HttpError = require('../errors/http-error');
const { authenticate } = require('../middleware/authenticate');
const { findPublicUser } = require('../auth/user-record');
const {
  assertAccessSecret,
  createAccessToken,
  createRefreshToken,
  hashRefreshToken,
} = require('../auth/tokens');
const {
  loginSchema,
  parse,
  refreshSchema,
} = require('../auth/validation');

const router = express.Router();
assertAccessSecret();
const passwordCost = 12;
const refreshDays = 30;
const dummyPasswordHash = bcrypt.hash(
  require('node:crypto').randomBytes(32).toString('hex'),
  passwordCost,
);

const authRateLimit = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
});

async function createSession(connection, userId, roles, deviceInfo) {
  const refreshToken = createRefreshToken();
  const [result] = await connection.execute(
    `INSERT INTO user_sessions
       (user_id, refresh_token_hash, device_info, expires_at)
     VALUES (?, ?, ?, DATE_ADD(UTC_TIMESTAMP(), INTERVAL ? DAY))`,
    [
      userId,
      hashRefreshToken(refreshToken),
      deviceInfo ? deviceInfo.slice(0, 500) : null,
      refreshDays,
    ],
  );
  const sessionId = String(result.insertId);
  const accessToken = createAccessToken(userId, sessionId, roles);

  return { accessToken, refreshToken };
}

async function userRoles(connection, userId) {
  const [rows] = await connection.execute(
    `SELECT LOWER(r.role_name) AS role_name
     FROM user_roles ur
     JOIN roles r ON r.role_id = ur.role_id
     WHERE ur.user_id = ?`,
    [userId],
  );
  return rows.map((row) => row.role_name);
}

function publicUser(user, roles) {
  return {
    id: String(user.user_id),
    fullName: user.full_name,
    phone: user.phone,
    email: user.email,
    profileImageUrl: user.profile_image_url,
    accountStatus: user.account_status,
    roles,
  };
}

router.post('/register', authRateLimit, (_request, _response, next) => {
  next(
    new HttpError(
      503,
      'Customer registration is unavailable until phone verification is configured.',
      { expose: true },
    ),
  );
});

function createLoginHandler(requiredRole) {
  return [
    authRateLimit,
    async (request, response, next) => {
      let connection;
      try {
        const input = parse(loginSchema, request.body);
        if (requiredRole && input.role && input.role !== requiredRole) {
          throw new HttpError(
            403,
            'This account cannot access the requested application.',
          );
        }
        connection = await pool.getConnection();
        const [users] = await connection.execute(
          `SELECT user_id, full_name, phone, email, profile_image_url,
                  password_hash, account_status
           FROM users WHERE phone = ? LIMIT 1`,
          [input.phone],
        );
        const user = users[0];
        const comparisonHash = user?.password_hash || (await dummyPasswordHash);
        const passwordMatches = await bcrypt.compare(
          input.password,
          comparisonHash,
        );
        if (!user || !passwordMatches || user.account_status !== 'active') {
          throw new HttpError(401, 'Phone number or password is incorrect.');
        }

        const roles = await userRoles(connection, user.user_id);
        if (roles.length === 0) {
          throw new HttpError(403, 'This account has no assigned application role.');
        }
        const roleToCheck = requiredRole ?? input.role;
        if (roleToCheck && !roles.includes(roleToCheck)) {
          throw new HttpError(
            403,
            'This account cannot access the requested application.',
          );
        }

        const tokens = await createSession(
          connection,
          user.user_id,
          roles,
          request.get('user-agent'),
        );
        response.json({ ...tokens, user: publicUser(user, roles) });
      } catch (error) {
        return next(error);
      } finally {
        if (connection) connection.release();
      }
    },
  ];
}

router.post('/login', ...createLoginHandler());

function createRefreshHandler(requiredRole) {
  return [
    authRateLimit,
    async (request, response, next) => {
      let connection;
      try {
        const input = parse(refreshSchema, request.body);
        connection = await pool.getConnection();
        const oldHash = hashRefreshToken(input.refreshToken);
        const [sessions] = await connection.execute(
          `SELECT s.session_id, s.user_id, u.account_status
           FROM user_sessions s
           JOIN users u ON u.user_id = s.user_id
           WHERE s.refresh_token_hash = ? AND s.revoked_at IS NULL
             AND s.expires_at > UTC_TIMESTAMP()
           LIMIT 1`,
          [oldHash],
        );
        const session = sessions[0];
        if (!session || session.account_status !== 'active') {
          throw new HttpError(401, 'Refresh token is invalid or expired.');
        }

        const roles = await userRoles(connection, session.user_id);
        if (requiredRole && !roles.includes(requiredRole)) {
          throw new HttpError(
            403,
            'This account cannot access the requested application.',
          );
        }
        const refreshToken = createRefreshToken();
        const [result] = await connection.execute(
          `UPDATE user_sessions
           SET refresh_token_hash = ?,
               expires_at = DATE_ADD(UTC_TIMESTAMP(), INTERVAL ? DAY)
           WHERE session_id = ? AND refresh_token_hash = ?
             AND revoked_at IS NULL AND expires_at > UTC_TIMESTAMP()`,
          [
            hashRefreshToken(refreshToken),
            refreshDays,
            session.session_id,
            oldHash,
          ],
        );
        if (result.affectedRows !== 1) {
          throw new HttpError(401, 'Refresh token is invalid or expired.');
        }

        response.json({
          accessToken: createAccessToken(
            session.user_id,
            session.session_id,
            roles,
          ),
          refreshToken,
        });
      } catch (error) {
        return next(error);
      } finally {
        if (connection) connection.release();
      }
    },
  ];
}

router.post('/refresh', ...createRefreshHandler());

async function revokeSession(request, response, next) {
  try {
    await pool.execute(
      `UPDATE user_sessions SET revoked_at = UTC_TIMESTAMP()
       WHERE session_id = ? AND user_id = ? AND revoked_at IS NULL`,
      [request.user.sessionId, request.user.id],
    );
    response.status(204).end();
  } catch (error) {
    return next(error);
  }
}

router.post('/logout', authenticate, revokeSession);

router.get('/me', authenticate, async (request, response, next) => {
  try {
    const user = await findPublicUser(pool, request.user.id);
    if (!user || user.accountStatus !== 'active') {
      throw new HttpError(401, 'Authentication has expired.');
    }
    response.json({ user });
  } catch (error) {
    return next(error);
  }
});

module.exports = {
  createLoginHandler,
  createRefreshHandler,
  revokeSession,
  router,
};
