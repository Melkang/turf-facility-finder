-- Turf Facility Finder
-- Stage 3 read-only validation queries for the fictional development dataset.

USE turf_facility_finder;

-- Expected record counts.
SELECT
    'organizations' AS table_name,
    COUNT(*) AS actual_count,
    3 AS expected_count,
    IF(COUNT(*) = 3, 'PASS', 'FAIL') AS result
FROM organizations
UNION ALL
SELECT 'facility_types', COUNT(*), 13, IF(COUNT(*) = 13, 'PASS', 'FAIL')
FROM facility_types
UNION ALL
SELECT 'addresses', COUNT(*), 6, IF(COUNT(*) = 6, 'PASS', 'FAIL')
FROM addresses
UNION ALL
SELECT 'facilities', COUNT(*), 6, IF(COUNT(*) = 6, 'PASS', 'FAIL')
FROM facilities
UNION ALL
SELECT 'facility_areas', COUNT(*), 10, IF(COUNT(*) = 10, 'PASS', 'FAIL')
FROM facility_areas
UNION ALL
SELECT 'contacts', COUNT(*), 3, IF(COUNT(*) = 3, 'PASS', 'FAIL')
FROM contacts
UNION ALL
SELECT 'data_sources', COUNT(*), 4, IF(COUNT(*) = 4, 'PASS', 'FAIL')
FROM data_sources
UNION ALL
SELECT 'evidence', COUNT(*), 14, IF(COUNT(*) = 14, 'PASS', 'FAIL')
FROM evidence
UNION ALL
SELECT 'photos', COUNT(*), 0, IF(COUNT(*) = 0, 'PASS', 'FAIL')
FROM photos
UNION ALL
SELECT 'opportunity_scores', COUNT(*), 6, IF(COUNT(*) = 6, 'PASS', 'FAIL')
FROM opportunity_scores
UNION ALL
SELECT
    'opportunity_score_reasons',
    COUNT(*),
    20,
    IF(COUNT(*) = 20, 'PASS', 'FAIL')
FROM opportunity_score_reasons
UNION ALL
SELECT 'vendors', COUNT(*), 1, IF(COUNT(*) = 1, 'PASS', 'FAIL')
FROM vendors
UNION ALL
SELECT 'users', COUNT(*), 1, IF(COUNT(*) = 1, 'PASS', 'FAIL')
FROM users
UNION ALL
SELECT 'vendor_users', COUNT(*), 1, IF(COUNT(*) = 1, 'PASS', 'FAIL')
FROM vendor_users
UNION ALL
SELECT 'saved_leads', COUNT(*), 2, IF(COUNT(*) = 2, 'PASS', 'FAIL')
FROM saved_leads;

-- Organization-to-Facility structure.
SELECT
    o.organization_name,
    COUNT(f.facility_id) AS facility_count
FROM organizations AS o
LEFT JOIN facilities AS f
    ON f.organization_id = o.organization_id
GROUP BY
    o.organization_id,
    o.organization_name
ORDER BY
    o.organization_id;

-- Facilities with their types and unique Addresses.
SELECT
    f.facility_name,
    ft.type_name AS facility_type,
    a.city,
    a.state_code,
    f.status
FROM facilities AS f
INNER JOIN facility_types AS ft
    ON ft.facility_type_id = f.facility_type_id
INNER JOIN addresses AS a
    ON a.address_id = f.address_id
ORDER BY
    f.facility_id;

-- Facility Area variety and area counts.
SELECT
    f.facility_name,
    COUNT(fa.facility_area_id) AS area_count,
    GROUP_CONCAT(
        DISTINCT fa.surface_type
        ORDER BY fa.surface_type
        SEPARATOR ', '
    ) AS surfaces,
    SUM(fa.estimated_area_sqft) AS total_estimated_area_sqft
FROM facilities AS f
LEFT JOIN facility_areas AS fa
    ON fa.facility_id = f.facility_id
GROUP BY
    f.facility_id,
    f.facility_name
ORDER BY
    f.facility_id;

-- This query must return zero rows. It detects Evidence assigned to an Area
-- belonging to a different Facility.
SELECT
    e.evidence_id,
    e.facility_id AS evidence_facility_id,
    fa.facility_id AS area_facility_id
FROM evidence AS e
INNER JOIN facility_areas AS fa
    ON fa.facility_area_id = e.facility_area_id
WHERE e.facility_id <> fa.facility_id;

-- Scores and the sum of their stored reason points.
SELECT
    f.facility_name,
    os.score,
    os.rating,
    COALESCE(SUM(osr.points), 0) AS reason_points,
    CASE
        WHEN os.score IS NULL AND COALESCE(SUM(osr.points), 0) = 0
            THEN 'PASS'
        WHEN os.score = COALESCE(SUM(osr.points), 0)
            THEN 'PASS'
        ELSE 'FAIL'
    END AS score_alignment
FROM opportunity_scores AS os
INNER JOIN facilities AS f
    ON f.facility_id = os.facility_id
LEFT JOIN opportunity_score_reasons AS osr
    ON osr.opportunity_score_id = os.opportunity_score_id
GROUP BY
    f.facility_id,
    f.facility_name,
    os.opportunity_score_id,
    os.score,
    os.rating
ORDER BY
    os.opportunity_score_id;

-- Rating distribution.
SELECT
    rating,
    COUNT(*) AS facility_count
FROM opportunity_scores
GROUP BY rating
ORDER BY rating;

-- Vendor membership and Saved Leads.
SELECT
    v.company_name,
    u.email AS saved_by_user,
    vu.role,
    f.facility_name,
    os.rating,
    sl.notes,
    sl.saved_at
FROM saved_leads AS sl
INNER JOIN vendors AS v
    ON v.vendor_id = sl.vendor_id
INNER JOIN users AS u
    ON u.user_id = sl.saved_by_user_id
INNER JOIN vendor_users AS vu
    ON vu.vendor_id = sl.vendor_id
   AND vu.user_id = sl.saved_by_user_id
INNER JOIN facilities AS f
    ON f.facility_id = sl.facility_id
LEFT JOIN opportunity_scores AS os
    ON os.facility_id = f.facility_id
ORDER BY
    sl.saved_at;

-- This query must return zero rows. It detects duplicate Vendor/Facility saves.
SELECT
    vendor_id,
    facility_id,
    COUNT(*) AS duplicate_count
FROM saved_leads
GROUP BY
    vendor_id,
    facility_id
HAVING COUNT(*) > 1;
