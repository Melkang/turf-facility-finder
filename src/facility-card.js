const numberFormatter = new Intl.NumberFormat('en-US');

const surfaceLabels = {
  grass: 'Grass',
  synthetic_turf: 'Synthetic Turf',
  mixed: 'Mixed',
  gravel: 'Gravel',
  concrete: 'Concrete',
  rubber: 'Rubber',
  dirt: 'Dirt',
  other: 'Other'
};

const ratingLabels = {
  high: 'High',
  medium: 'Medium',
  low: 'Low'
};

const surfaceBadgeClasses = {
  grass: 'badge-surface-grass',
  synthetic_turf: 'badge-surface-turf',
  mixed: 'badge-surface-mixed'
};

const ratingBadgeClasses = {
  high: 'badge-opportunity-high',
  medium: 'badge-opportunity-medium',
  low: 'badge-opportunity-low'
};

function formatAreaSize(areaSqft) {
  if (areaSqft === null || areaSqft === undefined || areaSqft === '') {
    return 'Size unknown';
  }

  const numericArea = Number(areaSqft);

  if (!Number.isFinite(numericArea) || numericArea <= 0) {
    return 'Size unknown';
  }

  return `${numberFormatter.format(numericArea)} sq ft`;
}

function formatSurface(knownSurfaceCount, singleSurface) {
  const numericSurfaceCount = Number(knownSurfaceCount);

  if (!Number.isFinite(numericSurfaceCount) || numericSurfaceCount <= 0) {
    return 'Surface unknown';
  }

  if (numericSurfaceCount > 1) {
    return 'Mixed';
  }

  return surfaceLabels[singleSurface] || 'Surface unknown';
}

function formatRating(rating) {
  return ratingLabels[rating] || null;
}

function formatSurfaceBadgeClass(knownSurfaceCount, singleSurface) {
  const numericSurfaceCount = Number(knownSurfaceCount);

  if (!Number.isFinite(numericSurfaceCount) || numericSurfaceCount <= 0) {
    return 'badge-surface-unknown';
  }

  if (numericSurfaceCount > 1) {
    return 'badge-surface-mixed';
  }

  return surfaceBadgeClasses[singleSurface] || 'badge-surface-unknown';
}

function formatRatingBadgeClass(rating) {
  return ratingBadgeClasses[rating] || null;
}

function formatPhone(phone) {
  if (typeof phone !== 'string' || phone.trim() === '') {
    return 'Phone unavailable';
  }

  return phone;
}

function toFacilityCard(row) {
  return {
    facilityId: row.facility_id,
    facilityName: row.facility_name,
    organizationName: row.organization_name,
    facilityType: row.facility_type,
    locationLabel: `${row.city}, ${row.state_code}`,
    areaLabel: formatAreaSize(row.displayed_area_sqft),
    surfaceLabel: formatSurface(
      row.known_surface_count,
      row.single_surface
    ),
    surfaceBadgeClass: formatSurfaceBadgeClass(
      row.known_surface_count,
      row.single_surface
    ),
    ratingLabel: formatRating(row.current_rating),
    ratingBadgeClass: formatRatingBadgeClass(row.current_rating),
    phoneLabel: formatPhone(row.primary_phone)
  };
}

module.exports = {
  formatAreaSize,
  formatSurface,
  formatRating,
  formatSurfaceBadgeClass,
  formatRatingBadgeClass,
  formatPhone,
  toFacilityCard
};
