const surfaceOptions = [
  { value: 'grass', label: 'Grass' },
  { value: 'synthetic-turf', label: 'Synthetic turf', databaseValue: 'synthetic_turf' },
  { value: 'mixed', label: 'Mixed' }
];

const environmentOptions = [
  { value: 'indoor', label: 'Indoor' },
  { value: 'outdoor', label: 'Outdoor' },
  { value: 'covered_outdoor', label: 'Covered outdoor' }
];

const areaTypeOptions = [
  { value: 'play_yard', label: 'Play yard' },
  { value: 'exercise_run', label: 'Exercise run' },
  { value: 'training_area', label: 'Training area' },
  { value: 'sports_area', label: 'Sports area' },
  { value: 'relief_area', label: 'Relief area' }
];

const sortOptions = [
  { value: 'relevant', label: 'Default (name A–Z)' },
  { value: 'area-desc', label: 'Area (largest)' },
  { value: 'area-asc', label: 'Area (smallest)' }
];

function readString(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function selectedOption(options, value) {
  return options.find((option) => option.value === value);
}

function parseFacilitySearch(query = {}) {
  const surface = selectedOption(surfaceOptions, query.surfaceType);
  const environment = selectedOption(environmentOptions, query.environmentType);
  const areaType = selectedOption(areaTypeOptions, query.areaType);
  const sort = selectedOption(sortOptions, query.sortBy);
  const facilityType = readString(query.facilityType);
  const minArea = readString(query.minAreaSqft);
  const minAreaSqft = /^\d+$/.test(minArea) ? Number(minArea) : null;

  return {
    location: readString(query.location).slice(0, 120),
    facilityType: /^[1-9]\d{0,19}$/.test(facilityType) &&
      BigInt(facilityType) <= 18446744073709551615n ? facilityType : '',
    surfaceType: surface?.value ?? '',
    databaseSurfaceType: surface?.databaseValue ?? surface?.value ?? '',
    environmentType: environment?.value ?? '',
    areaType: areaType?.value ?? '',
    minAreaSqft: Number.isSafeInteger(minAreaSqft) && minAreaSqft > 0 ? minAreaSqft : null,
    sortBy: sort?.value ?? 'relevant'
  };
}

function hasAreaFilters(filters) {
  return Boolean(filters.surfaceType || filters.environmentType ||
    filters.areaType || filters.minAreaSqft !== null);
}

function facilitySearchQuery(filters) {
  const query = new URLSearchParams();
  for (const key of ['location', 'facilityType', 'surfaceType', 'environmentType', 'areaType', 'minAreaSqft', 'sortBy']) {
    if (filters[key] && !(key === 'sortBy' && filters[key] === 'relevant')) {
      query.set(key, filters[key]);
    }
  }
  return query.size ? `?${query}` : '';
}

module.exports = {
  facilitySearchQuery,
  hasAreaFilters,
  parseFacilitySearch,
  searchOptions: { surfaceOptions, environmentOptions, areaTypeOptions, sortOptions }
};
