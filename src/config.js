const path = require('node:path');
const dotenv = require('dotenv');

dotenv.config({
  path: path.resolve(__dirname, '..', '.env'),
  quiet: true
});

const requiredEnvironmentVariables = [
  'DB_HOST',
  'DB_PORT',
  'DB_NAME',
  'DB_USER',
  'DB_PASSWORD'
];

const missingEnvironmentVariables = requiredEnvironmentVariables.filter(
  (variableName) => !process.env[variableName]
);

if (missingEnvironmentVariables.length > 0) {
  throw new Error(
    `Missing required environment variables: ${missingEnvironmentVariables.join(', ')}`
  );
}

function parsePort(variableName, value) {
  if (!/^\d+$/.test(value)) {
    throw new Error(`${variableName} must be a whole number.`);
  }

  const port = Number(value);

  if (port < 1 || port > 65535) {
    throw new Error(`${variableName} must be between 1 and 65535.`);
  }

  return port;
}

const config = {
  app: {
    port: parsePort('PORT', process.env.PORT || '3000')
  },
  database: {
    host: process.env.DB_HOST,
    port: parsePort('DB_PORT', process.env.DB_PORT),
    name: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD
  }
};

module.exports = config;
