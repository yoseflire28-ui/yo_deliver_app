const dotenv = require('dotenv');
const path = require('node:path');

dotenv.config({ path: path.resolve(__dirname, '../../.env') });

function required(name) {
  const value = process.env[name];
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

function getPort(value, name) {
  const port = Number(value);
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error(`${name} must be a valid TCP port.`);
  }
  return port;
}

const sslSetting = process.env.DB_SSL;
if (sslSetting !== 'true') {
  throw new Error('DB_SSL must be set to true for TiDB Cloud connections.');
}

const databaseName = required('DB_NAME');
if (databaseName !== 'yo_deliver') {
  throw new Error('DB_NAME must be set to yo_deliver.');
}

const jwtSecret = required('JWT_SECRET');
if (Buffer.byteLength(jwtSecret, 'utf8') < 32) {
  throw new Error('JWT_SECRET must contain at least 32 bytes.');
}

const config = Object.freeze({
  port: getPort(process.env.PORT || '3000', 'PORT'),
  nodeEnv: process.env.NODE_ENV || 'development',
  database: Object.freeze({
    host: required('DB_HOST'),
    port: getPort(required('DB_PORT'), 'DB_PORT'),
    user: required('DB_USER'),
    password: required('DB_PASSWORD'),
    name: databaseName,
  }),
});

module.exports = config;
