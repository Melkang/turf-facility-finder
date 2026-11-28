const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const ejs = require('ejs');
const { facilitySearchQuery, hasAreaFilters, parseFacilitySearch, searchOptions } = require('../src/facility-search');
const { buildFacilityListQuery } = require('../src/facility-repository');

test('maps the turf form value and binds matching-area and facility filters', () => {
  const filters = parseFacilitySearch({
    surfaceType: 'synthetic-turf',
    environmentType: 'indoor',
    minAreaSqft: '5000',
    location: 'Allentown,PA',
    sortBy: 'area-asc'
  });
  const { sql, params } = buildFacilityListQuery(filters);

  assert.equal(hasAreaFilters(filters), true);
  assert.deepEqual(params, ['synthetic_turf', 'indoor', 5000, 'Allentown, PA']);
  assert.match(sql, /AND surface_type = \?\s+AND environment_type = \?\s+GROUP BY facility_id\s+HAVING SUM\(estimated_area_sqft\) >= \?/);
  assert.match(sql, /ORDER BY matching_areas\.matching_area_sqft IS NULL, matching_areas\.matching_area_sqft ASC/);
});

test('unsupported and repeated filter values fall back to the default search', () => {
  const filters = parseFacilitySearch({
    surfaceType: ['grass', 'mixed'],
    environmentType: 'unsupported',
    minAreaSqft: '1e3',
    sortBy: 'constructor'
  });
  const { sql, params } = buildFacilityListQuery(filters);

  assert.equal(hasAreaFilters(filters), false);
  assert.deepEqual(params, []);
  assert.doesNotMatch(sql, /matching_areas/);
  assert.match(sql, /WHERE f\.status <> 'permanently_closed'/);
  assert.match(sql, /ORDER BY f\.facility_name ASC, f\.facility_id ASC$/);
});

test('search form and return links omit retired type filters', async () => {
  const filters = parseFacilitySearch({
    facilityType: '1101', areaType: 'play_yard', environmentType: 'outdoor'
  });
  const html = await ejs.renderFile(path.join(__dirname, '../views/index.ejs'), {
    filters, searchOptions, facilities: [], loadError: null, demoMode: false
  });
  assert.equal(facilitySearchQuery(filters), '?environmentType=outdoor');
  assert.match(html, /name="environmentType"/);
  assert.doesNotMatch(html, /name="(?:facilityType|areaType)"/);
  assert.deepEqual(buildFacilityListQuery(filters).params, ['outdoor']);
});
