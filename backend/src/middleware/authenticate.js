const jwt = require('jsonwebtoken');
const pool = require('../db/pool');
const HttpError = require('../errors/http-error');
const { verifyAccessToken } = require('../auth/tokens');

async function authenticate(request, _response, next) {
  const match = /^Bearer\s+([^\s]+)$/i.exec(
    request.headers.authorization || '',
  );
  if (!match) {
    return next(new HttpError(401, 'Authentication is required.'));
  }

  try {
    const claims = verifyAccessToken(match[1]);
    if (
      typeof claims.sub !== 'string' ||
      typeof claims.sid !== 'string' ||
      !/^\d+$/.test(claims.sub) ||
      !/^\d+$/.test(claims.sid)
    ) {
      return next(new HttpError(401, 'Authentication is invalid.'));
    }

    const [sessions] = await pool.execute(
      `SELECT u.user_id, u.account_status
       FROM user_sessions s
       JOIN users u ON u.user_id = s.user_id
       WHERE s.session_id = ? AND s.user_id = ?
         AND s.revoked_at IS NULL AND s.expires_at > UTC_TIMESTAMP()`,
      [claims.sid, claims.sub],
    );
    if (sessions.length === 0 || sessions[0].account_status !== 'active') {
      return next(new HttpError(401, 'Authentication has expired.'));
    }

    const [roleRows] = await pool.execute(
      `SELECT LOWER(r.role_name) AS role_name
       FROM user_roles ur
       JOIN roles r ON r.role_id = ur.role_id
       WHERE ur.user_id = ?`,
      [claims.sub],
    );

    request.user = {
      id: String(sessions[0].user_id),
      roles: roleRows.map((row) => row.role_name),
      sessionId: claims.sid,
    };
    return next();
  } catch (error) {
    if (
      error instanceof jwt.JsonWebTokenError ||
      error instanceof jwt.TokenExpiredError ||
      error instanceof jwt.NotBeforeError
    ) {
      return next(new HttpError(401, 'Authentication is invalid or expired.'));
    }
    return next(error);
  }
}

function requireRoles(...roles) {
  return (request, _response, next) => {
    if (!request.user || !roles.some((role) => request.user.roles.includes(role))) {
      return next(new HttpError(403, 'You are not allowed to access this resource.'));
    }
    return next();
  };
}

module.exports = { authenticate, requireRoles };
