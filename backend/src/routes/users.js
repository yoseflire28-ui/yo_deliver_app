const bcrypt = require('bcryptjs');
const express = require('express');
const { z } = require('zod');
const pool = require('../db/pool');
const HttpError = require('../errors/http-error');
const { findPublicUser } = require('../auth/user-record');
const { authenticate } = require('../middleware/authenticate');
const { changePasswordSchema, parse } = require('../auth/validation');

const updateUserSchema = z
  .object({
    fullName: z.string().trim().min(2).max(150).optional(),
    email: z
      .union([
        z.string().trim().toLowerCase().max(190).pipe(z.email()),
        z.null(),
      ])
      .optional(),
    profileImageUrl: z
      .union([
        z
          .string()
          .trim()
          .max(500)
          .url()
          .refine((value) => /^https?:/i.test(value)),
        z.null(),
      ])
      .optional(),
  })
  .strict();

function createUsersRouter({
  database = pool,
  authenticateMiddleware = authenticate,
} = {}) {
  const router = express.Router();
  router.use(authenticateMiddleware);

  router.get('/me', async (request, response, next) => {
    try {
      const user = await findPublicUser(database, request.user.id);
      if (!user || user.accountStatus !== 'active') {
        throw new HttpError(401, 'Authentication has expired.');
      }
      response.json({ user });
    } catch (error) {
      next(error);
    }
  });

  router.get('/:id', async (request, response, next) => {
    try {
      if (!/^\d+$/.test(request.params.id)) {
        throw new HttpError(400, 'User ID is invalid.');
      }
      const isSelf = request.params.id === request.user.id;
      const isAdmin = request.user.roles.includes('admin');
      if (!isSelf && !isAdmin) {
        throw new HttpError(403, 'You cannot access another user profile.');
      }

      const user = await findPublicUser(database, request.params.id);
      if (!user) throw new HttpError(404, 'User was not found.');
      response.json({ user });
    } catch (error) {
      next(error);
    }
  });

  router.put('/me', async (request, response, next) => {
    try {
      const input = parse(updateUserSchema, request.body);
      const updates = [];
      const values = [];
      if (input.fullName !== undefined) {
        updates.push('full_name = ?');
        values.push(input.fullName);
      }
      if (input.email !== undefined) {
        updates.push('email = ?');
        values.push(input.email);
      }
      if (input.profileImageUrl !== undefined) {
        updates.push('profile_image_url = ?');
        values.push(input.profileImageUrl);
      }
      if (updates.length === 0) {
        throw new HttpError(400, 'Provide at least one profile field to update.');
      }

      values.push(request.user.id);
      const [result] = await database.execute(
        `UPDATE users SET ${updates.join(', ')} WHERE user_id = ?`,
        values,
      );
      if (result.affectedRows !== 1) {
        throw new HttpError(404, 'User was not found.');
      }

      const user = await findPublicUser(database, request.user.id);
      response.json({ user });
    } catch (error) {
      if (error.code === 'ER_DUP_ENTRY') {
        return next(new HttpError(409, 'That email address is already in use.'));
      }
      return next(error);
    }
  });

  router.patch('/me/password', async (request, response, next) => {
    let connection;
    let transactionStarted = false;
    try {
      const input = parse(changePasswordSchema, request.body);
      connection = await database.getConnection();
      await connection.beginTransaction();
      transactionStarted = true;

      const [users] = await connection.execute(
        `SELECT password_hash, account_status
         FROM users
         WHERE user_id = ?
         FOR UPDATE`,
        [request.user.id],
      );
      const user = users[0];
      if (!user || user.account_status !== 'active') {
        throw new HttpError(401, 'Authentication has expired.');
      }
      if (
        !user.password_hash ||
        !(await bcrypt.compare(input.currentPassword, user.password_hash))
      ) {
        throw new HttpError(401, 'Current password is incorrect.');
      }
      if (await bcrypt.compare(input.newPassword, user.password_hash)) {
        throw new HttpError(400, 'Choose a password you have not used before.');
      }

      const passwordHash = await bcrypt.hash(input.newPassword, 12);
      await connection.execute(
        `UPDATE users
         SET password_hash = ?, updated_at = UTC_TIMESTAMP()
         WHERE user_id = ?`,
        [passwordHash, request.user.id],
      );
      await connection.execute(
        `UPDATE user_sessions
         SET revoked_at = UTC_TIMESTAMP()
         WHERE user_id = ? AND session_id <> ? AND revoked_at IS NULL`,
        [request.user.id, request.user.sessionId],
      );
      await connection.commit();
      transactionStarted = false;
      return response.status(204).end();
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

module.exports = { createUsersRouter, router: createUsersRouter() };
