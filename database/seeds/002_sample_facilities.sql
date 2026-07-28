-- Turf Facility Finder
-- Stage 3 fictional organizations, addresses, facilities, areas, and contacts.
-- Development IDs:
--   organizations:  2001-2003
--   addresses:      3001-3006
--   facilities:     4001-4006
--   facility_areas: 5001-5010
--   contacts:       6001-6003

USE turf_facility_finder;

START TRANSACTION;

INSERT INTO organizations (
    organization_id,
    organization_name,
    website_url,
    created_at,
    updated_at
)
VALUES
    (
        2001,
        'Keystone Canine Collective',
        'https://keystonecanine.example',
        '2026-07-01 10:00:00',
        '2026-07-01 10:00:00'
    ),
    (
        2002,
        'Tri-State Animal Haven Network',
        'https://tristateanimalhaven.example',
        '2026-07-01 10:00:00',
        '2026-07-01 10:00:00'
    ),
    (
        2003,
        'Hudson Valley Companion Care',
        'https://hudsonvalleycompanion.example',
        '2026-07-01 10:00:00',
        '2026-07-01 10:00:00'
    );

INSERT INTO addresses (
    address_id,
    address_line_1,
    address_line_2,
    city,
    state_code,
    postal_code,
    country_code,
    latitude,
    longitude,
    created_at,
    updated_at
)
VALUES
    (
        3001,
        '100 Sample Yard Lane',
        NULL,
        'Allentown',
        'PA',
        '18101',
        'US',
        40.602300,
        -75.471400,
        '2026-07-01 10:15:00',
        '2026-07-01 10:15:00'
    ),
    (
        3002,
        '240 Demo Paws Avenue',
        NULL,
        'Easton',
        'PA',
        '18042',
        'US',
        40.688400,
        -75.220700,
        '2026-07-01 10:15:00',
        '2026-07-01 10:15:00'
    ),
    (
        3003,
        '75 Training Loop',
        'Building B',
        'Bethlehem',
        'PA',
        '18018',
        'US',
        40.625900,
        -75.370500,
        '2026-07-01 10:15:00',
        '2026-07-01 10:15:00'
    ),
    (
        3004,
        '310 Shelter Commons',
        NULL,
        'Morristown',
        'NJ',
        '07960',
        'US',
        40.797000,
        -74.477300,
        '2026-07-01 10:15:00',
        '2026-07-01 10:15:00'
    ),
    (
        3005,
        '88 Community Run Road',
        NULL,
        'Mahwah',
        'NJ',
        '07430',
        'US',
        41.088700,
        -74.143800,
        '2026-07-01 10:15:00',
        '2026-07-01 10:15:00'
    ),
    (
        3006,
        '420 Example Care Drive',
        NULL,
        'Newburgh',
        'NY',
        '12550',
        'US',
        41.503400,
        -74.010400,
        '2026-07-01 10:15:00',
        '2026-07-01 10:15:00'
    );

INSERT INTO facilities (
    facility_id,
    organization_id,
    facility_type_id,
    address_id,
    facility_name,
    primary_website,
    primary_phone,
    google_place_id,
    status,
    last_verified_at,
    created_at,
    updated_at
)
VALUES
    (
        4001,
        2001,
        1101,
        3001,
        'Keystone Canine Club – Allentown',
        'https://keystonecanine.example/allentown',
        '610-555-0101',
        NULL,
        'active',
        '2026-07-10 10:00:00',
        '2026-07-01 10:30:00',
        '2026-07-10 10:00:00'
    ),
    (
        4002,
        2001,
        1102,
        3002,
        'Keystone Canine Lodge – Easton',
        'https://keystonecanine.example/easton',
        '610-555-0102',
        NULL,
        'active',
        '2026-07-11 10:00:00',
        '2026-07-01 10:30:00',
        '2026-07-11 10:00:00'
    ),
    (
        4003,
        2001,
        1103,
        3003,
        'Keystone Canine Training – Bethlehem',
        'https://keystonecanine.example/bethlehem',
        NULL,
        NULL,
        'active',
        '2026-07-12 10:00:00',
        '2026-07-01 10:30:00',
        '2026-07-12 10:00:00'
    ),
    (
        4004,
        2002,
        1104,
        3004,
        'Tri-State Animal Haven – Morristown',
        'https://tristateanimalhaven.example/morristown',
        '973-555-0101',
        NULL,
        'active',
        '2026-07-12 11:00:00',
        '2026-07-01 10:30:00',
        '2026-07-12 11:00:00'
    ),
    (
        4005,
        2002,
        1105,
        3005,
        'Tri-State Community Dog Park – Mahwah',
        NULL,
        NULL,
        NULL,
        'active',
        '2026-07-13 10:00:00',
        '2026-07-01 10:30:00',
        '2026-07-13 10:00:00'
    ),
    (
        4006,
        2003,
        1106,
        3006,
        'Hudson Valley Animal Care – Newburgh',
        'https://hudsonvalleycompanion.example/newburgh',
        '845-555-0101',
        NULL,
        'unknown',
        NULL,
        '2026-07-01 10:30:00',
        '2026-07-01 10:30:00'
    );

INSERT INTO facility_areas (
    facility_area_id,
    facility_id,
    area_name,
    area_type,
    environment_type,
    surface_type,
    estimated_area_sqft,
    synthetic_turf_present,
    fenced,
    covered,
    condition_rating,
    measurement_method,
    measurement_confidence,
    created_at,
    updated_at
)
VALUES
    (
        5001, 4001, 'Main Outdoor Play Yard', 'play_yard', 'outdoor',
        'grass', 12000, FALSE, TRUE, FALSE, 'poor',
        'estimated_from_imagery', 'high',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5002, 4001, 'Indoor Playroom', 'play_yard', 'indoor',
        'rubber', 3500, FALSE, NULL, TRUE, 'good',
        'reported', 'high',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5003, 4002, 'Large Exercise Run', 'exercise_run', 'outdoor',
        'mixed', 8500, FALSE, TRUE, FALSE, 'fair',
        'estimated_from_imagery', 'medium',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5004, 4002, 'Covered Relief Area', 'relief_area',
        'covered_outdoor', 'synthetic_turf', 1800, TRUE, TRUE, TRUE,
        'good', 'reported', 'high',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5005, 4003, 'Indoor Training Floor', 'training_area', 'indoor',
        'rubber', 6000, FALSE, NULL, TRUE, 'good',
        'manual_measurement', 'high',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5006, 4003, 'Small Relief Pad', 'relief_area', 'outdoor',
        'concrete', 900, FALSE, TRUE, FALSE, 'fair',
        'reported', 'medium',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5007, 4004, 'Main Shelter Yard', 'play_yard', 'outdoor',
        'grass', 18000, FALSE, TRUE, FALSE, 'poor',
        'estimated_from_imagery', 'high',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5008, 4004, 'Covered Exercise Run', 'exercise_run',
        'covered_outdoor', 'dirt', 4500, FALSE, TRUE, TRUE, 'fair',
        'estimated_from_imagery', 'medium',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5009, 4005, 'Community Dog Run', 'exercise_run', 'outdoor',
        'mixed', 15000, FALSE, TRUE, FALSE, 'fair',
        'estimated_from_map', 'medium',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    ),
    (
        5010, 4006, 'Animal Relief Area', 'relief_area', 'outdoor',
        'unknown', 2200, NULL, TRUE, FALSE, 'unknown',
        'estimated_from_map', 'low',
        '2026-07-05 09:00:00', '2026-07-05 09:00:00'
    );

INSERT INTO contacts (
    contact_id,
    facility_id,
    contact_name,
    job_title,
    email,
    phone,
    is_primary,
    created_at,
    updated_at
)
VALUES
    (
        6001,
        4001,
        'General office',
        NULL,
        'allentown@keystonecanine.example',
        '610-555-0111',
        TRUE,
        '2026-07-05 10:00:00',
        '2026-07-05 10:00:00'
    ),
    (
        6002,
        4004,
        'Facility manager',
        'Facility Manager',
        'morristown@tristateanimalhaven.example',
        '973-555-0112',
        TRUE,
        '2026-07-05 10:00:00',
        '2026-07-05 10:00:00'
    ),
    (
        6003,
        4006,
        'General office',
        NULL,
        'care@hudsonvalleycompanion.example',
        '845-555-0113',
        TRUE,
        '2026-07-05 10:00:00',
        '2026-07-05 10:00:00'
    );

COMMIT;
