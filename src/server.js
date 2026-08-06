const app = require('./app');
const config = require('./config');

const server = app.listen(config.app.port, () => {
  console.log(
    `Turf Facility Finder is running at http://localhost:${config.app.port}`
  );
});

server.on('error', (error) => {
  console.error(`Unable to start Turf Facility Finder: ${error.message}`);
  process.exitCode = 1;
});
