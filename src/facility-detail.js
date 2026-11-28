const { formatAreaSize, formatRating, formatRatingBadgeClass, formatSurface } = require('./facility-card');
const { searchOptions } = require('./facility-search');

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

function toFacilityDetail({ facility, areas, contacts, scoreRows }) {
  const rating = scoreRows[0]?.rating;
  const ratingLabel = formatRating(rating);
  return {
    name: facility.facility_name,
    organization: facility.organization_name,
    type: facility.facility_type,
    addressLines: [
      facility.address_line_1,
      facility.address_line_2,
      `${facility.city}, ${facility.state_code}${facility.postal_code ? ` ${facility.postal_code}` : ''}`
    ].filter(Boolean),
    website: webLink(facility.primary_website),
    phone: facility.primary_phone,
    ratingLabel,
    ratingClass: formatRatingBadgeClass(rating),
    areas: areas.map((area) => ({
      name: area.area_name || searchOptions.areaTypeOptions.find(({ value }) => value === area.area_type)?.label || 'Area',
      environment: searchOptions.environmentOptions.find(({ value }) => value === area.environment_type)?.label || 'Environment unknown',
      surface: formatSurface(1, area.surface_type),
      size: formatAreaSize(area.estimated_area_sqft)
    })),
    contacts: contacts.filter((contact) => contact.contact_name || contact.email || contact.phone),
    reasons: ratingLabel ? scoreRows.filter((row) => row.reason_label).map((row) => ({
      label: row.reason_label,
      source: webLink(row.source_url)
    })) : []
  };
}

module.exports = { toFacilityDetail };
