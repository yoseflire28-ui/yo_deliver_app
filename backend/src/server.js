const app = require('./app');
const config = require('./config/env');

const server = app.listen(config.port, () => {
  console.log(`YO Deliver API listening on port ${config.port}.`);
});

server.on('error', (error) => {
  console.error('API server failed to start:', error.code || 'SERVER_ERROR');
  process.exitCode = 1;
});

async function shutdown() {
  server.close(async () => {
    const pool = require('./db/pool');
    await pool.end();
    process.exit(0);
  });
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
