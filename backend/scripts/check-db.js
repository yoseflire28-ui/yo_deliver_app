const pool = require('../src/db/pool');

async function inspectDatabase() {
  try {
    const [identityRows] = await pool.query(
      'SELECT DATABASE() AS database_name, VERSION() AS server_version',
    );
    const [schemaRows] = await pool.query(
      `SELECT SCHEMA_NAME AS schema_name
       FROM information_schema.SCHEMATA
       ORDER BY SCHEMA_NAME`,
    );
    const [tableRows] = await pool.query(
      `SELECT TABLE_NAME AS table_name, TABLE_TYPE AS table_type
       FROM information_schema.TABLES
       WHERE TABLE_SCHEMA = DATABASE()
       ORDER BY TABLE_NAME`,
    );
    const [columnRows] = await pool.query(
      `SELECT TABLE_NAME AS table_name, COLUMN_NAME AS column_name,
              COLUMN_TYPE AS column_type, IS_NULLABLE AS is_nullable,
              COLUMN_KEY AS column_key
       FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE()
       ORDER BY TABLE_NAME, ORDINAL_POSITION`,
    );

    console.log(JSON.stringify({
      connection: 'ok',
      database: identityRows[0].database_name,
      serverVersion: identityRows[0].server_version,
      availableSchemas: schemaRows.map((row) => row.schema_name),
      tables: tableRows,
      columns: columnRows,
    }, null, 2));
  } catch (error) {
    console.error(
      `Database connection or inspection failed (${error.code || 'UNKNOWN_ERROR'}).`,
    );
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

inspectDatabase();
