const path = require('node:path');
const express = require('express');

const { createDemoAccess } = require('./demo-access');
const { getFacilityRows, getFacilityDetail } = require('./facility-repository');
const { toFacilityCard } = require('./facility-card');
const { toFacilityDetail } = require('./facility-detail');
const { facilitySearchQuery, hasAreaFilters, parseFacilitySearch, searchOptions } = require('./facility-search');

const app = express();

app.set('views', path.join(__dirname, '..', 'views'));
app.set('view engine', 'ejs');

const demoAccess = createDemoAccess();
app.locals.demoMode = Boolean(demoAccess);
if (demoAccess) app.use(demoAccess);

app.use(express.static(path.join(__dirname, '..', 'public')));

app.get('/', async (request, response) => {
  const filters = parseFacilitySearch(request.query);
  const page = { filters, searchOptions, areaFiltered: hasAreaFilters(filters), searchQuery: facilitySearchQuery(filters) };

  try {
    const rows = await getFacilityRows(filters);
    const facilities = rows.map(toFacilityCard);

    response.render('index', {
      ...page,
      facilities,
      loadError: null
    });
  } catch (error) {
    console.error(
      'Unable to load the facility list:',
      error.code || 'UNKNOWN_DATABASE_ERROR'
    );

    response.status(500).render('index', {
      ...page,
      facilities: [],
      loadError: 'Facility information could not be loaded. Please try again later.'
    });
  }
});

app.get('/facilities/:facilityId', async (request, response) => {
  const { facilityId } = request.params;
  const backHref = '/' + facilitySearchQuery(parseFacilitySearch(request.query)) + '#results';
  const unavailable = () => response.status(404).render('facility-detail', {
    backHref, detail: null, message: 'This facility is unavailable.'
  });

  if (!/^[1-9]\d{0,19}$/.test(facilityId) || BigInt(facilityId) > 18446744073709551615n) {
    return unavailable();
  }

  try {
    const data = await getFacilityDetail(facilityId);
    if (!data) return unavailable();
    return response.render('facility-detail', {
      backHref,
      detail: toFacilityDetail(data, { demoMode: app.locals.demoMode }),
      message: null
    });
  } catch (error) {
    console.error('Unable to load facility details:', error.code || 'UNKNOWN_DATABASE_ERROR');
    return response.status(500).render('facility-detail', {
      backHref, detail: null, message: 'Facility information could not be loaded. Please try again later.'
    });
  }
});

app.use((request, response) => {
  response.status(404).type('text/plain').send('Page not found.');
});

module.exports = app;
