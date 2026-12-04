const express = require('express');
const { z } = require('zod');
const pool = require('../db/pool');
const HttpError = require('../errors/http-error');
const { findPublicUser } = require('../auth/user-record');
const { authenticate } = require('../middleware/authenticate');
const { parse } = require('../auth/validation');

const router = express.Router();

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
          .max(2048)
          .url()
          .refine((value) => /^https?:/i.test(value)),
        z.null(),
      ])
      .optional(),
  })
  .strict();

router.use(authenticate);

router.get('/me', async (request, response, next) => {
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

    const user = await findPublicUser(pool, request.params.id);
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
    const [result] = await pool.execute(
      `UPDATE users SET ${updates.join(', ')} WHERE user_id = ?`,
      values,
    );
    if (result.affectedRows !== 1) {
      throw new HttpError(404, 'User was not found.');
    }

    const user = await findPublicUser(pool, request.user.id);
    response.json({ user });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return next(new HttpError(409, 'That email address is already in use.'));
    }
    return next(error);
  }
});

module.exports = router;
