const express = require('express');
const pool = require('../db/pool');

const router = express.Router();

router.get('/health', async (_request, response) => {
  try {
    await pool.query('SELECT 1');
    response.status(200).json({
      status: 'ok',
      api: 'ok',
      database: 'ok',
    });
  } catch (_error) {
    response.status(503).json({
      status: 'degraded',
      api: 'ok',
      database: 'unavailable',
    });
  }
});

module.exports = router;
