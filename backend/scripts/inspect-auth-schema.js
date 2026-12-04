const pool = require('../src/db/pool');

const tables = [
  'users',
  'roles',
  'user_roles',
  'user_sessions',
  'restaurants',
  'restaurant_staff',
];

async function inspectAuthSchema() {
  try {
    const [columns] = await pool.query(
      `SELECT TABLE_NAME AS table_name, COLUMN_NAME AS column_name,
              COLUMN_TYPE AS column_type, IS_NULLABLE AS is_nullable,
              COLUMN_DEFAULT AS column_default, COLUMN_KEY AS column_key,
              EXTRA AS extra
       FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN (?)
       ORDER BY TABLE_NAME, ORDINAL_POSITION`,
      [tables],
    );
    const [foreignKeys] = await pool.query(
      `SELECT TABLE_NAME AS table_name, COLUMN_NAME AS column_name,
              REFERENCED_TABLE_NAME AS referenced_table,
              REFERENCED_COLUMN_NAME AS referenced_column
       FROM information_schema.KEY_COLUMN_USAGE
       WHERE TABLE_SCHEMA = DATABASE()
         AND TABLE_NAME IN (?)
         AND REFERENCED_TABLE_NAME IS NOT NULL
       ORDER BY TABLE_NAME, COLUMN_NAME`,
      [tables],
    );
    const [roles] = await pool.query(
      'SELECT role_id, role_name FROM roles ORDER BY role_id',
    );

    console.log(JSON.stringify({ columns, foreignKeys, roles }, null, 2));
  } catch (error) {
    console.error(
      `Authentication schema inspection failed (${error.code || 'UNKNOWN_ERROR'}).`,
    );
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

inspectAuthSchema();
