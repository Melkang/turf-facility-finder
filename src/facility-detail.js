const { formatAreaSize, formatRating, formatRatingBadgeClass, formatSurface } = require('./facility-card');
const { searchOptions } = require('./facility-search');

const areaTypeLabels = {
  play_yard: 'Play yard',
  exercise_run: 'Exercise run',
  training_area: 'Training area',
  sports_area: 'Sports area',
  relief_area: 'Relief area'
};

function webLink(value) {
  if (!value) return null;
  try {
    const url = new URL(value);
    return ['http:', 'https:'].includes(url.protocol) && !url.username && !url.password
      ? url.href : null;
  } catch {
    return null;
  }
}

function isSampleLink(link) {
  if (!link) return false;
  const host = new URL(link).hostname.replace(/\.$/, '');
  return host === 'example' || host.endsWith('.example') ||
    /(?:^|\.)example\.(?:com|net|org)$/.test(host);
}

function toFacilityDetail({ facility, areas, contacts, scoreRows }, { demoMode = false } = {}) {
  const rating = scoreRows[0]?.rating;
  const ratingLabel = formatRating(rating);
  const website = webLink(facility.primary_website);
  const websiteIsSample = demoMode && isSampleLink(website);
  return {
    name: facility.facility_name,
    organization: facility.organization_name,
    type: facility.facility_type,
    typeDescription: facility.facility_type_description,
    addressLines: [
      facility.address_line_1,
      facility.address_line_2,
      `${facility.city}, ${facility.state_code}${facility.postal_code ? ` ${facility.postal_code}` : ''}`
    ].filter(Boolean),
    website: websiteIsSample ? null : website,
    websiteIsSample,
    phone: facility.primary_phone,
    ratingLabel,
    ratingClass: formatRatingBadgeClass(rating),
    areas: areas.map((area) => {
      const type = Object.hasOwn(areaTypeLabels, area.area_type) ? areaTypeLabels[area.area_type] : 'Area type unknown';
      const name = area.area_name || (type === 'Area type unknown' ? 'Area' : type);
      const environment = searchOptions.environmentOptions.find(({ value }) => value === area.environment_type)?.label || 'Environment unknown';
      return {
        name,
        description: [type.toLowerCase() === name.toLowerCase() ? null : type, environment, formatSurface(1, area.surface_type)]
          .filter(Boolean)
          .join(' · '),
        size: formatAreaSize(area.estimated_area_sqft)
      };
    }),
    contacts: contacts.filter((contact) => contact.contact_name || contact.email || contact.phone),
    reasons: ratingLabel ? scoreRows.filter((row) => row.reason_label).map((row) => {
      const source = webLink(row.source_url);
      return { label: row.reason_label, source: demoMode && isSampleLink(source) ? null : source };
    }) : []
  };
}

module.exports = { toFacilityDetail };
