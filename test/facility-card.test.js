const test = require('node:test');
const assert = require('node:assert/strict');

const {
  formatAreaSize,
  formatSurface,
  formatRating,
  formatPhone,
  toFacilityCard
} = require('../src/facility-card');

test('formats a known animal-use area with thousands separators', () => {
  assert.equal(formatAreaSize(15500), '15,500 sq ft');
});

test('displays Size unknown when the area size is missing', () => {
  assert.equal(formatAreaSize(null), 'Size unknown');
});

test('displays the one known surface', () => {
  assert.equal(formatSurface(1, 'grass'), 'Grass');
});

test('displays Mixed when several known surfaces exist', () => {
  assert.equal(formatSurface(2, 'grass'), 'Mixed');
});

test('displays Surface unknown when no known surface exists', () => {
  assert.equal(formatSurface(0, null), 'Surface unknown');
});

test('formats the synthetic turf database value for display', () => {
  assert.equal(formatSurface(1, 'synthetic_turf'), 'Synthetic Turf');
});

test('formats a high opportunity rating', () => {
  assert.equal(formatRating('high'), 'High');
});

test('formats a medium opportunity rating', () => {
  assert.equal(formatRating('medium'), 'Medium');
});

test('formats a low opportunity rating', () => {
  assert.equal(formatRating('low'), 'Low');
});

test('does not create a badge label for an unrated score', () => {
  assert.equal(formatRating('unrated'), null);
});

test('does not create a badge label when the score is missing', () => {
  assert.equal(formatRating(null), null);
});

test('keeps an available facility phone unchanged', () => {
  assert.equal(formatPhone('610-555-0101'), '610-555-0101');
});

test('displays Phone unavailable when the facility phone is missing', () => {
  assert.equal(formatPhone(null), 'Phone unavailable');
});

test('converts a database row into a card-ready object', () => {
  const databaseRow = {
    facility_id: 4001,
    facility_name: 'Keystone Canine Club – Allentown',
    organization_name: 'Keystone Canine Collective',
    facility_type: 'Dog Daycare',
    city: 'Allentown',
    state_code: 'PA',
    displayed_area_sqft: '15500',
    known_surface_count: 2,
    single_surface: 'grass',
    current_rating: 'high',
    primary_phone: '610-555-0101'
  };

  assert.deepEqual(toFacilityCard(databaseRow), {
    facilityId: 4001,
    facilityName: 'Keystone Canine Club – Allentown',
    organizationName: 'Keystone Canine Collective',
    facilityType: 'Dog Daycare',
    locationLabel: 'Allentown, PA',
    areaLabel: '15,500 sq ft',
    surfaceLabel: 'Mixed',
    ratingLabel: 'High',
    phoneLabel: '610-555-0101'
  });
});
