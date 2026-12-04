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

async function findPublicUser(connection, userId) {
  const [users] = await connection.execute(
    `SELECT user_id, full_name, phone, email, profile_image_url, account_status
     FROM users WHERE user_id = ? LIMIT 1`,
    [userId],
  );
  const user = users[0];
  if (!user) return null;

  const [roleRows] = await connection.execute(
    `SELECT LOWER(r.role_name) AS role_name
     FROM user_roles ur
     JOIN roles r ON r.role_id = ur.role_id
     WHERE ur.user_id = ?`,
    [userId],
  );
  return publicUser(
    user,
    roleRows.map((row) => row.role_name),
  );
}

module.exports = { findPublicUser, publicUser };
