const express = require('express');
const { router: authRouter } = require('./routes/auth');
const healthRouter = require('./routes/health');
const ownerRouter = require('./routes/owner');
const { createRestaurantRouter } = require('./routes/restaurants');
const { router: usersRouter } = require('./routes/users');

const app = express();

app.disable('x-powered-by');
app.use(express.json({ limit: '1mb' }));
app.use('/api', healthRouter);
app.use('/api/restaurants', createRestaurantRouter());
app.use('/api/auth', authRouter);
app.use('/api/users', usersRouter);
app.use('/api/owner', ownerRouter);

app.use((error, _request, response, _next) => {
  const status = Number.isInteger(error.status) ? error.status : 500;
  console.error('Unhandled API error:', error.code || 'INTERNAL_ERROR');
  response.status(status).json({
    error: error.expose ? error.message : 'Internal server error.',
  });
});

module.exports = app;
