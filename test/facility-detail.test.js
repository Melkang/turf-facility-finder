const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const ejs = require('ejs');
const { toFacilityDetail } = require('../src/facility-detail');
const { facilitySearchQuery, parseFacilitySearch } = require('../src/facility-search');

const facility = {
  facility_name: 'Demo Dog Lodge',
  organization_name: 'Demo Canine',
  facility_type: 'Dog Boarding',
  facility_type_description: 'Overnight dog care.',
  city: 'Easton',
  state_code: 'PA',
  primary_website: 'https://example.com'
};

test('detail shows separately measured areas and rejects unsafe evidence links', async () => {
  const detail = toFacilityDetail({
    facility,
    contacts: [],
    areas: [
      { area_name: 'Outdoor Yard', area_type: 'play_yard', environment_type: 'outdoor', surface_type: 'grass', estimated_area_sqft: 3000 },
      { area_name: 'Indoor Run', area_type: 'exercise_run', environment_type: 'indoor', surface_type: 'synthetic_turf', estimated_area_sqft: null }
    ],
    scoreRows: [
      { rating: 'high', reason_label: 'Worn grass', source_url: 'javascript:alert(1)' }
    ]
  });
  const backHref = '/?surfaceType=grass&sortBy=area-asc#results';
  const html = await ejs.renderFile(path.join(__dirname, '../views/facility-detail.ejs'), {
    detail, backHref, message: null, demoMode: false
  });
  assert.match(html, /Dog Boarding[\s\S]*Overnight dog care\./);
  assert.match(html, /Outdoor Yard[\s\S]*Play yard · Outdoor · Grass[\s\S]*Est\. 3,000 sq ft/);
  assert.match(html, /Indoor Run[\s\S]*Exercise run · Indoor · Synthetic Turf[\s\S]*Size unknown/);
  assert.match(html, /High opportunity[\s\S]*Worn grass/);
  assert.match(html, /href="\/\?surfaceType=grass&amp;sortBy=area-asc#results"/);
  assert.doesNotMatch(html, /javascript:|id="contacts-title"/);
});

test('unrated facilities have no opportunity section', () => {
  const detail = toFacilityDetail({ facility, contacts: [], areas: [], scoreRows: [{ rating: 'unrated' }] });
  assert.equal(detail.ratingLabel, null);
  assert.deepEqual(detail.reasons, []);
});

test('detail return query preserves supported filters and strips external targets', () => {
  const filters = parseFacilitySearch({
    location: 'Easton, PA',
    surfaceType: 'synthetic-turf',
    minAreaSqft: '1500',
    sortBy: 'area-desc',
    returnTo: 'https://example.com'
  });
  assert.equal(facilitySearchQuery(filters), '?location=Easton%2C+PA&surfaceType=synthetic-turf&minAreaSqft=1500&sortBy=area-desc');
});
