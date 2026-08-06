const assert = require('node:assert/strict');

const pool = require('../src/db');
const { getFacilityRows } = require('../src/facility-repository');
const { toFacilityCard } = require('../src/facility-card');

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
  } catch (error) {
    console.error(`FAIL: ${error.message}`);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

verifyFacilityList();
