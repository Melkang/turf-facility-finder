const { hasAreaFilters, parseFacilitySearch } = require('./facility-search');

const areaSummary = `
  area_summary AS (
    SELECT
      facility_id,
      SUM(
        CASE
          WHEN area_type <> 'unknown'
            AND estimated_area_sqft IS NOT NULL
          THEN estimated_area_sqft
        END
      ) AS displayed_area_sqft,
      COUNT(
        DISTINCT CASE
          WHEN area_type <> 'unknown'
            AND surface_type <> 'unknown'
          THEN surface_type
        END
      ) AS known_surface_count,
      MIN(
        CASE
          WHEN area_type <> 'unknown'
            AND surface_type <> 'unknown'
          THEN surface_type
        END
      ) AS single_surface
    FROM facility_areas
    GROUP BY facility_id
  )`;

const rankedScores = `
  ranked_scores AS (
    SELECT
      opportunity_score_id,
      facility_id,
      rating,
      ROW_NUMBER() OVER (
        PARTITION BY facility_id
        ORDER BY calculated_at DESC, opportunity_score_id DESC
      ) AS score_rank
    FROM opportunity_scores
  )`;

const facilityList = (sizeColumn) => `
  SELECT
    f.facility_id,
    f.facility_name,
    o.organization_name,
    ft.type_name AS facility_type,
    a.city,
    a.state_code,
    ${sizeColumn} AS displayed_area_sqft,
    area_summary.known_surface_count,
    area_summary.single_surface,
    ranked_scores.rating AS current_rating,
    f.primary_phone
  FROM facilities AS f
  INNER JOIN organizations AS o
    ON o.organization_id = f.organization_id
  INNER JOIN facility_types AS ft
    ON ft.facility_type_id = f.facility_type_id
  INNER JOIN addresses AS a
    ON a.address_id = f.address_id
  LEFT JOIN area_summary
    ON area_summary.facility_id = f.facility_id
  LEFT JOIN ranked_scores
    ON ranked_scores.facility_id = f.facility_id
    AND ranked_scores.score_rank = 1
`;

function buildFacilityListQuery(filters = parseFacilitySearch()) {
  const params = [];
  const conditions = ["f.status <> 'permanently_closed'"];
  const ctes = [areaSummary, rankedScores];
  const areaConditions = [];

  for (const [column, value] of [
    ['surface_type', filters.databaseSurfaceType],
    ['environment_type', filters.environmentType],
    ['area_type', filters.areaType]
  ]) {
    if (value) {
      areaConditions.push(`${column} = ?`);
      params.push(value);
    }
  }

  let sizeColumn = 'area_summary.displayed_area_sqft';
  let matchingJoin = '';

  if (hasAreaFilters(filters)) {
    const sizeCondition = filters.minAreaSqft === null ? '' : 'HAVING SUM(estimated_area_sqft) >= ?';
    if (sizeCondition) params.push(filters.minAreaSqft);
    ctes.push(`
      matching_areas AS (
        SELECT facility_id, SUM(estimated_area_sqft) AS matching_area_sqft
        FROM facility_areas
        WHERE area_type <> 'unknown'
          ${areaConditions.map((condition) => `AND ${condition}`).join('\n          ')}
        GROUP BY facility_id
        ${sizeCondition}
      )`);
    sizeColumn = 'matching_areas.matching_area_sqft';
    matchingJoin = 'INNER JOIN matching_areas ON matching_areas.facility_id = f.facility_id';
  }

  if (filters.location) {
    const location = filters.location.replace(/\s*,\s*/g, ', ');
    if (/^[a-z]{2}$/i.test(location)) {
      conditions.push('a.state_code = ?');
      params.push(location.toUpperCase());
    } else if (/^\d/.test(location)) {
      conditions.push('a.postal_code = ?');
      params.push(location);
    } else {
      conditions.push("INSTR(CONCAT_WS(', ', a.city, a.state_code), ?) > 0");
      params.push(location);
    }
  }
  if (filters.facilityType) {
    conditions.push('f.facility_type_id = CAST(? AS UNSIGNED)');
    params.push(filters.facilityType);
  }

  const nameOrder = 'f.facility_name ASC, f.facility_id ASC';
  const areaOrder = {
    'area-asc': `${sizeColumn} IS NULL, ${sizeColumn} ASC, ${nameOrder}`,
    'area-desc': `${sizeColumn} IS NULL, ${sizeColumn} DESC, ${nameOrder}`
  };
  const order = Object.hasOwn(areaOrder, filters.sortBy) ? areaOrder[filters.sortBy] : nameOrder;
  const sql = `WITH ${ctes.join(',\n')}
    ${facilityList(sizeColumn)}
    ${matchingJoin}
    WHERE ${conditions.join(' AND ')}
    ORDER BY ${order}`;
  return { sql, params };
}

async function getFacilityRows(filters) {
  const pool = require('./db');
  const { sql, params } = buildFacilityListQuery(filters);
  const [rows] = await pool.execute(sql, params);
  return rows;
}

async function getFacilityTypes() {
  const pool = require('./db');
  const [rows] = await pool.execute(
    'SELECT facility_type_id, type_name FROM facility_types ORDER BY type_name'
  );
  return rows;
}

async function getFacilityDetail(facilityId) {
  const pool = require('./db');
  const [facilities] = await pool.execute(`
    SELECT f.facility_name, f.primary_phone, f.primary_website, o.organization_name,
      ft.type_name AS facility_type, a.address_line_1, a.address_line_2,
      a.city, a.state_code, a.postal_code
    FROM facilities AS f
    JOIN organizations AS o ON o.organization_id = f.organization_id
    JOIN facility_types AS ft ON ft.facility_type_id = f.facility_type_id
    JOIN addresses AS a ON a.address_id = f.address_id
    WHERE f.facility_id = CAST(? AS UNSIGNED) AND f.status <> 'permanently_closed'
  `, [facilityId]);
  if (!facilities.length) return null;

  const results = await Promise.all([
    pool.execute(`
      SELECT area_name, area_type, environment_type, surface_type, estimated_area_sqft
      FROM facility_areas WHERE facility_id = CAST(? AS UNSIGNED)
      ORDER BY facility_area_id
    `, [facilityId]),
    pool.execute(`
      SELECT contact_name, job_title, email, phone
      FROM contacts WHERE facility_id = CAST(? AS UNSIGNED)
      ORDER BY is_primary DESC, contact_id
    `, [facilityId]),
    pool.execute(`
      SELECT s.rating, r.reason_label, e.source_url
      FROM (
        SELECT opportunity_score_id, rating, facility_id
        FROM opportunity_scores WHERE facility_id = CAST(? AS UNSIGNED)
        ORDER BY calculated_at DESC, opportunity_score_id DESC LIMIT 1
      ) AS s
      LEFT JOIN opportunity_score_reasons AS r ON r.opportunity_score_id = s.opportunity_score_id
      LEFT JOIN evidence AS e ON e.evidence_id = r.evidence_id AND e.facility_id = s.facility_id
      ORDER BY r.points DESC, r.opportunity_score_reason_id
    `, [facilityId])
  ]);
  const [[areas], [contacts], [scoreRows]] = results;
  return { facility: facilities[0], areas, contacts, scoreRows };
}

module.exports = {
  buildFacilityListQuery,
  getFacilityRows,
  getFacilityTypes,
  getFacilityDetail
};
