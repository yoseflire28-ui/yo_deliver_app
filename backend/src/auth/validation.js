const { z } = require('zod');

const phone = z
  .string()
  .trim()
  .transform((value) => value.replace(/\s+/g, ''))
  .pipe(
    z
      .string()
      .regex(
        /^\+251[79]\d{8}$/,
        'Enter a valid Ethiopian phone number.',
      ),
  );

const password = z
  .string()
  .min(8, 'Password must be at least 8 characters.')
  .max(72, 'Password must be at most 72 characters.')
  .refine((value) => Buffer.byteLength(value, 'utf8') <= 72, {
    message: 'Password is too long.',
  });

const optionalEmail = z.preprocess(
  (value) => (typeof value === 'string' && value.trim() === '' ? undefined : value),
  z.string().trim().toLowerCase().max(190).pipe(z.email()).optional(),
);

const registerSchema = z.object({
  fullName: z.string().trim().min(2).max(150),
  phone,
  email: optionalEmail,
  password,
});

const loginSchema = z.object({
  phone,
  password: z
    .string()
    .min(1, 'Enter your password.')
    .refine((value) => Buffer.byteLength(value, 'utf8') <= 72, {
      message: 'Password is too long.',
    }),
  role: z
    .enum(['customer', 'restaurant_owner', 'waiter', 'rider', 'admin'])
    .optional(),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(32).max(256),
});

function parse(schema, value) {
  const result = schema.safeParse(value);
  if (!result.success) {
    const message = result.error.issues
      .map((issue) => issue.message)
      .join(' ');
    const error = new Error(message || 'Request validation failed.');
    error.status = 400;
    throw error;
  }
  return result.data;
}

module.exports = {
  loginSchema,
  parse,
  refreshSchema,
  registerSchema,
};
