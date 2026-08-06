const pool = require('./db');

const facilityListQuery = `
  WITH area_summary AS (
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
  ),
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
  )
  SELECT
    f.facility_id,
    f.facility_name,
    o.organization_name,
    ft.type_name AS facility_type,
    a.city,
    a.state_code,
    area_summary.displayed_area_sqft,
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
  ORDER BY f.facility_name ASC, f.facility_id ASC
`;

async function getFacilityRows() {
  const [rows] = await pool.execute(facilityListQuery);
  return rows;
}

module.exports = {
  getFacilityRows
};
