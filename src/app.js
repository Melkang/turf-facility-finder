const path = require('node:path');
const express = require('express');

const { getFacilityRows } = require('./facility-repository');
const { toFacilityCard } = require('./facility-card');

const app = express();

app.set('views', path.join(__dirname, '..', 'views'));
app.set('view engine', 'ejs');

app.use(express.static(path.join(__dirname, '..', 'public')));

app.get('/', async (request, response) => {
  try {
    const rows = await getFacilityRows();
    const facilities = rows.map(toFacilityCard);

    response.render('index', {
      facilities,
      loadError: null
    });
  } catch (error) {
    console.error(
      'Unable to load the facility list:',
      error.code || 'UNKNOWN_DATABASE_ERROR'
    );

    response.status(500).render('index', {
      facilities: [],
      loadError: 'Facility information could not be loaded. Please try again later.'
    });
  }
});

app.use((request, response) => {
  response.status(404).type('text/plain').send('Page not found.');
});

module.exports = app;
