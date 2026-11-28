const assert = require('node:assert/strict');

const pool = require('../src/db');
const { getFacilityRows, getFacilityDetail } = require('../src/facility-repository');
const { toFacilityCard } = require('../src/facility-card');
const { parseFacilitySearch } = require('../src/facility-search');

const expectedCards = [
  {
    facilityId: 4006,
    facilityName: 'Hudson Valley Animal Care – Newburgh',
    organizationName: 'Hudson Valley Companion Care',
    facilityType: 'Mixed Animal Facility',
    locationLabel: 'Newburgh, NY',
    areaLabel: '2,200 sq ft',
    surfaceLabel: 'Surface unknown',
    surfaceBadgeClass: 'badge-surface-unknown',
    ratingLabel: null,
    ratingBadgeClass: null,
    phoneLabel: '845-555-0101'
  },
  {
    facilityId: 4001,
    facilityName: 'Keystone Canine Club – Allentown',
    organizationName: 'Keystone Canine Collective',
    facilityType: 'Dog Daycare',
    locationLabel: 'Allentown, PA',
    areaLabel: '15,500 sq ft',
    surfaceLabel: 'Mixed',
    surfaceBadgeClass: 'badge-surface-mixed',
    ratingLabel: 'High',
    ratingBadgeClass: 'badge-opportunity-high',
    phoneLabel: '610-555-0101'
  },
  {
    facilityId: 4002,
    facilityName: 'Keystone Canine Lodge – Easton',
    organizationName: 'Keystone Canine Collective',
    facilityType: 'Dog Boarding',
    locationLabel: 'Easton, PA',
    areaLabel: '10,300 sq ft',
    surfaceLabel: 'Mixed',
    surfaceBadgeClass: 'badge-surface-mixed',
    ratingLabel: 'Medium',
    ratingBadgeClass: 'badge-opportunity-medium',
    phoneLabel: '610-555-0102'
  },
  {
    facilityId: 4003,
    facilityName: 'Keystone Canine Training – Bethlehem',
    organizationName: 'Keystone Canine Collective',
    facilityType: 'Dog Training Center',
    locationLabel: 'Bethlehem, PA',
    areaLabel: '6,900 sq ft',
    surfaceLabel: 'Mixed',
    surfaceBadgeClass: 'badge-surface-mixed',
    ratingLabel: 'Low',
    ratingBadgeClass: 'badge-opportunity-low',
    phoneLabel: 'Phone unavailable'
  },
  {
    facilityId: 4004,
    facilityName: 'Tri-State Animal Haven – Morristown',
    organizationName: 'Tri-State Animal Haven Network',
    facilityType: 'Animal Shelter',
    locationLabel: 'Morristown, NJ',
    areaLabel: '22,500 sq ft',
    surfaceLabel: 'Mixed',
    surfaceBadgeClass: 'badge-surface-mixed',
    ratingLabel: 'High',
    ratingBadgeClass: 'badge-opportunity-high',
    phoneLabel: '973-555-0101'
  },
  {
    facilityId: 4005,
    facilityName: 'Tri-State Community Dog Park – Mahwah',
    organizationName: 'Tri-State Animal Haven Network',
    facilityType: 'Dog Park',
    locationLabel: 'Mahwah, NJ',
    areaLabel: '15,000 sq ft',
    surfaceLabel: 'Mixed',
    surfaceBadgeClass: 'badge-surface-mixed',
    ratingLabel: 'Medium',
    ratingBadgeClass: 'badge-opportunity-medium',
    phoneLabel: 'Phone unavailable'
  }
];

async function verifyFacilityList() {
  try {
    const rows = await getFacilityRows();
    const cards = rows.map(toFacilityCard);
    const uniqueFacilityIds = new Set(cards.map((card) => card.facilityId));

    assert.equal(cards.length, 6, 'Expected exactly six facility cards.');
    console.log('PASS: The query returned exactly six facility cards.');

    assert.equal(
      uniqueFacilityIds.size,
      cards.length,
      'Expected every facility card to have a unique facility ID.'
    );
    console.log('PASS: Every facility ID is unique.');

    assert.deepEqual(
      cards,
      expectedCards,
      'The facility-card results do not match the approved Stage 3 fixture.'
    );
    console.log('PASS: All facility-card values match the approved fixture.');

    const search = (query) => getFacilityRows(parseFacilitySearch(query));
    const allentown = await search({ location: 'Allentown', minAreaSqft: '15000' });
    assert.deepEqual(allentown.map((row) => [Number(row.facility_id), Number(row.displayed_area_sqft)]), [
      [4001, 15500]
    ]);

    const indoorGrass = await search({ surfaceType: 'grass', environmentType: 'indoor' });
    assert.deepEqual(indoorGrass, []);

    const turf = await search({ surfaceType: 'synthetic-turf' });
    assert.deepEqual(turf.map((row) => [Number(row.facility_id), Number(row.displayed_area_sqft)]), [
      [4002, 1800]
    ]);
    assert.deepEqual(await search({ surfaceType: 'synthetic-turf', minAreaSqft: '5000' }), []);
    console.log('PASS: Area filters use matching sizes and return each facility once.');

    const easton = await getFacilityDetail('4002');
    assert.equal(easton.facility.city, 'Easton');
    assert.ok(easton.facility.facility_type_description);
    assert.deepEqual(easton.areas.map((area) => area.area_type), ['exercise_run', 'relief_area']);
    assert.deepEqual(easton.areas.map((area) => [area.surface_type, Number(area.estimated_area_sqft)]), [
      ['mixed', 8500], ['synthetic_turf', 1800]
    ]);
    assert.ok(easton.scoreRows.some((row) => row.rating === 'medium' && row.reason_label));
    const newburgh = await getFacilityDetail('4006');
    assert.equal(newburgh.scoreRows[0]?.rating, 'unrated');
    assert.equal(await getFacilityDetail('18446744073709551615'), null);
    console.log('PASS: Facility details show individual areas and current rating reasons.');
  } catch (error) {
    console.error(`FAIL: ${error.message}`);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

verifyFacilityList();
