-- Turf Facility Finder
-- Stage 3 fictional reference data.
-- Development IDs:
--   facility_types: 1101-1106
--   data_sources:   1201-1204

USE turf_facility_finder;

START TRANSACTION;

INSERT INTO facility_types (
    facility_type_id,
    type_name,
    description,
    created_at,
    updated_at
)
VALUES
    (
        1101,
        'Dog Daycare',
        'Daytime dog-care facility.',
        '2026-07-01 09:00:00',
        '2026-07-01 09:00:00'
    ),
    (
        1102,
        'Dog Boarding',
        'Overnight dog-boarding facility.',
        '2026-07-01 09:00:00',
        '2026-07-01 09:00:00'
    ),
    (
        1103,
        'Dog Training Center',
        'Indoor or outdoor dog-training facility.',
        '2026-07-01 09:00:00',
        '2026-07-01 09:00:00'
    ),
    (
        1104,
        'Animal Shelter',
        'Animal shelter with exercise areas.',
        '2026-07-01 09:00:00',
        '2026-07-01 09:00:00'
    ),
    (
        1105,
        'Dog Park',
        'Public or private dog activity area.',
        '2026-07-01 09:00:00',
        '2026-07-01 09:00:00'
    ),
    (
        1106,
        'Mixed Animal Facility',
        'Animal-care facility serving more than one use.',
        '2026-07-01 09:00:00',
        '2026-07-01 09:00:00'
    );

INSERT INTO data_sources (
    data_source_id,
    source_name,
    collection_method,
    base_url,
    last_imported_at,
    created_at,
    updated_at
)
VALUES
    (
        1201,
        'Fictional Facility Website Research',
        'manual_research',
        'https://facilities.example',
        NULL,
        '2026-07-01 09:15:00',
        '2026-07-01 09:15:00'
    ),
    (
        1202,
        'Fictional Public Map Listing',
        'manual_research',
        'https://maps.example',
        NULL,
        '2026-07-01 09:15:00',
        '2026-07-01 09:15:00'
    ),
    (
        1203,
        'Manual Aerial Review',
        'manual_research',
        NULL,
        NULL,
        '2026-07-01 09:15:00',
        '2026-07-01 09:15:00'
    ),
    (
        1204,
        'Fictional Review Summary',
        'manual_research',
        'https://reviews.example',
        NULL,
        '2026-07-01 09:15:00',
        '2026-07-01 09:15:00'
    );

COMMIT;
