const test = require('node:test');
const assert = require('node:assert/strict');
const { hasAreaFilters, parseFacilitySearch } = require('../src/facility-search');
const { buildFacilityListQuery } = require('../src/facility-repository');

test('maps the turf form value and binds matching-area and facility filters', () => {
  const filters = parseFacilitySearch({
    surfaceType: 'synthetic-turf',
    environmentType: 'indoor',
    areaType: 'play_yard',
    minAreaSqft: '5000',
    location: 'Allentown,PA',
    facilityType: '1101',
    sortBy: 'area-asc'
  });
  const { sql, params } = buildFacilityListQuery(filters);

  assert.equal(hasAreaFilters(filters), true);
  assert.deepEqual(params, ['synthetic_turf', 'indoor', 'play_yard', 5000, 'Allentown, PA', '1101']);
  assert.match(sql, /AND surface_type = \?\s+AND environment_type = \?\s+AND area_type = \?\s+GROUP BY facility_id\s+HAVING SUM\(estimated_area_sqft\) >= \?/);
  assert.match(sql, /ORDER BY matching_areas\.matching_area_sqft IS NULL, matching_areas\.matching_area_sqft ASC/);
});

test('unsupported and repeated filter values fall back to the default search', () => {
  const filters = parseFacilitySearch({
    surfaceType: ['grass', 'mixed'],
    environmentType: 'unsupported',
    areaType: 'unknown',
    minAreaSqft: '1e3',
    facilityType: '0',
    sortBy: 'constructor'
  });
  const { sql, params } = buildFacilityListQuery(filters);

  assert.equal(hasAreaFilters(filters), false);
  assert.deepEqual(params, []);
  assert.doesNotMatch(sql, /matching_areas/);
  assert.match(sql, /WHERE f\.status <> 'permanently_closed'/);
  assert.match(sql, /ORDER BY f\.facility_name ASC, f\.facility_id ASC$/);
});
