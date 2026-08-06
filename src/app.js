const express = require('express');

const app = express();

app.use((request, response) => {
  response.status(404).type('text/plain').send('Page not found.');
});

module.exports = app;
